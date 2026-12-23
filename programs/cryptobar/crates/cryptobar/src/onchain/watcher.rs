use std::collections::{BTreeMap, BTreeSet};
use std::fs;
use std::io;
use std::path::{Path, PathBuf};
use std::time::Duration;

use super::balance::Balance;
use super::chain::Chain;
use super::decode::{decode_bitcoin, decode_ethereum, decode_solana};
use super::error::OnchainError;
use super::wallet::Wallet;
use crate::clock;
use crate::files;
use crate::http::{self, Patience};
use crate::paths;

const MAX_RESPONSE_BYTES: u64 = 64 * 1024;
const TTL: Duration = Duration::from_secs(300);

fn endpoint(chain: Chain) -> String {
    let (variable, public) = match chain {
        Chain::Bitcoin => ("CRYPTOBAR_BTC_API", "https://mempool.space/api"),
        Chain::Ethereum => ("CRYPTOBAR_ETH_RPC", "https://ethereum-rpc.publicnode.com"),
        Chain::Solana => ("CRYPTOBAR_SOL_RPC", "https://api.mainnet-beta.solana.com"),
    };
    http::base_url(variable, public)
}

/// Balances read for a set of wallets, with the reads that failed.
///
/// A wallet whose read failed keeps its previous balance when one is cached: the
/// failure is listed so that the caller can tell the user, never swallowed.
#[derive(Debug, Default)]
pub struct Refresh {
    /// Balances read successfully, one per wallet.
    pub balances: Vec<Balance>,
    /// Reads that failed, with their cause.
    pub failures: Vec<OnchainError>,
}

/// Balance reader, with its disk cache.
#[derive(Debug)]
pub struct Watcher {
    agent: ureq::Agent,
    path: PathBuf,
}

impl Watcher {
    /// Watcher whose balance cache lives in `cache_dir`.
    #[must_use]
    pub fn new(cache_dir: &Path) -> Self {
        Self {
            agent: http::agent(Patience::ESSENTIAL),
            path: cache_dir.join("wallets.json"),
        }
    }

    /// Cached balances, with no network access at all. This is what the bar reads.
    #[must_use]
    pub fn cached(&self, wallets: &[Wallet]) -> Refresh {
        match self.read() {
            Ok(stored) => Refresh {
                balances: Self::select(&stored, wallets),
                failures: Vec::new(),
            },
            Err(failure) => Refresh {
                balances: Vec::new(),
                failures: vec![failure],
            },
        }
    }

    /// Up-to-date balances: the still-fresh entries come from the cache, the
    /// others from the chain. A failed read leaves the previous value in place
    /// rather than wiping the portfolio, and is listed in the failures.
    #[must_use]
    pub fn refresh(&self, wallets: &[Wallet]) -> Refresh {
        let mut failures = Vec::new();
        let cached = self.read().unwrap_or_else(|failure| {
            failures.push(failure);
            BTreeMap::new()
        });
        let mut balances = watched_only(&cached, wallets);
        let now = clock::unix_seconds();
        for wallet in wallets.iter().filter(|wallet| wallet.enabled) {
            if balances
                .get(&wallet.address)
                .is_some_and(|balance| is_fresh(balance, now))
            {
                continue;
            }
            match self.read_balance(wallet, now) {
                Ok(balance) => {
                    balances.insert(wallet.address.clone(), balance);
                }
                Err(failure) => failures.push(failure),
            }
        }
        if balances != cached
            && let Err(failure) = self.write(&balances)
        {
            failures.push(failure);
        }
        Refresh {
            balances: Self::select(&balances, wallets),
            failures,
        }
    }

    fn read_balance(&self, wallet: &Wallet, now: u64) -> Result<Balance, OnchainError> {
        wallet.validate()?;
        Ok(Balance {
            chain: wallet.chain,
            address: wallet.address.clone(),
            amount: self.fetch(wallet.chain, &wallet.address)?,
            fetched_at: now,
        })
    }

    fn select(stored: &BTreeMap<String, Balance>, wallets: &[Wallet]) -> Vec<Balance> {
        wallets
            .iter()
            .filter(|wallet| wallet.enabled)
            .filter_map(|wallet| stored.get(&wallet.address).cloned())
            .collect()
    }

    fn fetch(&self, chain: Chain, address: &str) -> Result<f64, OnchainError> {
        let base = endpoint(chain);
        match chain {
            Chain::Bitcoin => {
                let url = format!("{base}/address/{address}");
                decode_bitcoin(&self.get(&url)?)
            }
            Chain::Ethereum => {
                let body = self.rpc(&base, "eth_getBalance", &[address.into(), "latest".into()])?;
                decode_ethereum(&body)
            }
            Chain::Solana => {
                let body = self.rpc(&base, "getBalance", &[address.into()])?;
                decode_solana(&body)
            }
        }
    }

    fn get(&self, url: &str) -> Result<String, OnchainError> {
        let response = self.agent.get(url).call()?;
        Ok(http::text(response, MAX_RESPONSE_BYTES)?)
    }

    fn rpc(
        &self,
        url: &str,
        method: &str,
        params: &[serde_json::Value],
    ) -> Result<String, OnchainError> {
        let request = serde_json::json!({
            "jsonrpc": "2.0",
            "id": 1,
            "method": method,
            "params": params,
        });
        let response = self.agent.post(url).send_json(&request)?;
        Ok(http::text(response, MAX_RESPONSE_BYTES)?)
    }

    fn read(&self) -> Result<BTreeMap<String, Balance>, OnchainError> {
        match fs::read_to_string(&self.path) {
            Ok(raw) => Ok(serde_json::from_str(&raw)?),
            Err(absent) if absent.kind() == io::ErrorKind::NotFound => Ok(BTreeMap::new()),
            Err(unreadable) => Err(unreadable.into()),
        }
    }

    fn write(&self, balances: &BTreeMap<String, Balance>) -> Result<(), OnchainError> {
        if let Some(dir) = self.path.parent() {
            paths::ensure_dir(dir)?;
        }
        files::replace(&self.path, &serde_json::to_vec(balances)?)?;
        Ok(())
    }
}

fn watched_only(
    balances: &BTreeMap<String, Balance>,
    wallets: &[Wallet],
) -> BTreeMap<String, Balance> {
    let watched: BTreeSet<&str> = wallets
        .iter()
        .map(|wallet| wallet.address.as_str())
        .collect();
    balances
        .iter()
        .filter(|(address, _)| watched.contains(address.as_str()))
        .map(|(address, balance)| (address.clone(), balance.clone()))
        .collect()
}

fn is_fresh(balance: &Balance, now: u64) -> bool {
    now.saturating_sub(balance.fetched_at) < TTL.as_secs()
}
