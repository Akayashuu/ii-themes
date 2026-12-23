use toml_edit::{Item, Table, Value};

use super::editor::Editor;
use super::error::EditError;
use super::tables;
use crate::config::Config;
use crate::onchain::Wallet;

const WALLETS: &str = "wallets";

impl Editor {
    /// Adds a wallet watched read-only.
    ///
    /// The address is validated before any write: a private key or a recovery
    /// phrase never reaches the disk.
    ///
    /// # Errors
    /// Fails when the address is not a public address of the given chain, when
    /// it is already watched, or for the reasons of [`Self::apply`].
    pub fn add_wallet(&self, wallet: &Wallet) -> Result<Config, EditError> {
        wallet.validate()?;
        self.apply(|document| {
            let watched = Config::parse(&document.to_string())?.wallets;
            let address = wallet.address.trim();
            if watched.iter().any(|known| known.address.trim() == address) {
                return Err(EditError::WalletAlreadyWatched);
            }
            tables::push(document, WALLETS, table_of(wallet))
        })
    }

    /// Removes the watched wallet at the given index.
    ///
    /// # Errors
    /// Fails when the index is out of the list, or for the reasons of
    /// [`Self::apply`].
    pub fn remove_wallet(&self, index: usize) -> Result<Config, EditError> {
        self.apply(|document| tables::remove(document, WALLETS, index))
    }
}

fn table_of(wallet: &Wallet) -> Table {
    let mut table = Table::new();
    table.insert("chain", Item::Value(Value::from(wallet.chain.slug())));
    table.insert("address", Item::Value(Value::from(wallet.address.trim())));
    if let Some(label) = &wallet.label {
        table.insert("label", Item::Value(Value::from(label.as_str())));
    }
    if !wallet.enabled {
        table.insert("enabled", Item::Value(Value::from(false)));
    }
    table
}

#[cfg(test)]
mod tests {
    use crate::config_edit::fixtures::{editor, seed};
    use crate::onchain::{Chain, Wallet};
    use std::fs;

    fn wallet(chain: Chain, address: &str, label: Option<&str>) -> Wallet {
        Wallet {
            chain,
            address: address.to_owned(),
            label: label.map(ToOwned::to_owned),
            enabled: true,
        }
    }

    #[test]
    fn a_public_address_is_added_then_removed() {
        let (_guard, editor) = editor();
        seed(&editor, "coins = [\"bitcoin\"]\n");
        let config = editor
            .add_wallet(&wallet(
                Chain::Bitcoin,
                "bc1qar0srrr7xfkvy5l643lydnw9re59gtzzwf5mdq",
                Some("Ledger"),
            ))
            .unwrap();
        assert_eq!(config.wallets.len(), 1);
        assert_eq!(config.wallets.first().unwrap().title(), "Ledger");
        let after_removal = editor.remove_wallet(0).unwrap();
        assert_eq!(after_removal.wallets.len(), 0);
    }

    #[test]
    fn a_recovery_phrase_never_touches_the_disk() {
        let (_guard, editor) = editor();
        let original = "coins = [\"bitcoin\"]\n";
        seed(&editor, original);
        editor
            .add_wallet(&wallet(
                Chain::Bitcoin,
                "abandon abandon abandon ability",
                None,
            ))
            .unwrap_err();
        assert_eq!(fs::read_to_string(editor.path()).unwrap(), original);
    }

    #[test]
    fn the_same_address_is_not_watched_twice() {
        let (_guard, editor) = editor();
        seed(&editor, "coins = [\"ethereum\"]\n");
        let address = "0xd8dA6BF26964aF9D7eEd9e03E53415D37aA96045";
        editor
            .add_wallet(&wallet(Chain::Ethereum, address, None))
            .unwrap();
        editor
            .add_wallet(&wallet(Chain::Ethereum, address, None))
            .unwrap_err();
    }
}
