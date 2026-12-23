use std::fs;
use std::io::ErrorKind;

use serde::{Deserialize, Serialize};

use super::key::{is_market_entry, markets_key, series_key};
use super::store::CachedSource;
use super::{Cached, Entry};
use crate::clock;
use crate::model::{CoinId, Currency, Quote, Range, Series};
use crate::source::{PriceSource, SearchHit, SourceError};

impl<S: PriceSource> CachedSource<S> {
    fn get_or_refresh<T, F>(&self, key: &str, fetch: F) -> Result<Cached<T>, SourceError>
    where
        T: Serialize + for<'de> Deserialize<'de> + Clone,
        F: FnOnce() -> Result<T, SourceError>,
    {
        let existing = self.read::<T>(key);
        let now_secs = clock::unix_seconds();

        if let Some(entry) = &existing
            && self.is_fresh(entry.fetched_at, now_secs)
        {
            return Ok(Cached {
                value: entry.value.clone(),
                fetched_at: entry.fetched_at,
                stale: false,
            });
        }

        let blocked = now_secs < self.backoff().retry_after;
        let lock = if blocked { None } else { self.try_lock()? };

        if lock.is_none() {
            return match existing {
                Some(entry) => Ok(served_stale(entry)),
                None if blocked => Err(SourceError::Backoff),
                None => fetch().and_then(|value| self.keep(key, value, now_secs)),
            };
        }

        match fetch() {
            Ok(value) => {
                if let Err(failure) = self.clear_failure() {
                    self.note(failure);
                }
                self.keep(key, value, now_secs)
            }
            Err(err) => {
                let retry_after = match &err {
                    SourceError::RateLimited { retry_after } => *retry_after,
                    SourceError::Status(_)
                    | SourceError::Decode(_)
                    | SourceError::Transport(_)
                    | SourceError::EmptySeries(_)
                    | SourceError::Backoff
                    | SourceError::Cache(_)
                    | SourceError::Directory(_) => None,
                };
                self.record_failure(retry_after);
                match existing {
                    Some(entry) => Ok(served_stale(entry)),
                    None => Err(err),
                }
            }
        }
    }

    fn keep<T: Serialize + Clone>(
        &self,
        key: &str,
        value: T,
        fetched_at: u64,
    ) -> Result<Cached<T>, SourceError> {
        self.write(
            key,
            &Entry {
                fetched_at,
                value: value.clone(),
            },
        )?;
        Ok(Cached {
            value,
            fetched_at,
            stale: false,
        })
    }

    /// Quotes, served from the cache as long as it is fresh.
    ///
    /// # Errors
    /// Fails only when the network fails **and** no cache exists.
    pub fn markets_cached(
        &self,
        ids: &[CoinId],
        vs: Currency,
    ) -> Result<Cached<Vec<Quote>>, SourceError> {
        self.get_or_refresh(&markets_key(ids, vs), || self.source.markets(ids, vs))
    }

    /// Quotes as the disk holds them, without ever touching the network: what
    /// a window shows while it opens, before a worker refreshes it.
    #[must_use]
    pub fn markets_stored(&self, ids: &[CoinId], vs: Currency) -> Option<Cached<Vec<Quote>>> {
        let entry = self.read::<Vec<Quote>>(&markets_key(ids, vs))?;
        let stale = !self.is_fresh(entry.fetched_at, clock::unix_seconds());
        Some(Cached {
            value: entry.value,
            fetched_at: entry.fetched_at,
            stale,
        })
    }

    /// Price series, cached per (cryptocurrency, range) pair.
    ///
    /// # Errors
    /// Fails only when the network fails **and** no cache exists.
    pub fn series_cached(
        &self,
        id: &CoinId,
        range: Range,
        vs: Currency,
    ) -> Result<Cached<Series>, SourceError> {
        self.get_or_refresh(&series_key(id, range, vs), || {
            self.source.series(id, range, vs)
        })
    }

    /// Search: never cached, it is one-shot and interactive.
    ///
    /// # Errors
    /// See [`SourceError`].
    pub fn search(&self, term: &str) -> Result<Vec<SearchHit>, SourceError> {
        self.source.search(term)
    }

    /// Removes the cached prices and resets the backoff. Whatever else lives in
    /// the directory, such as the wallet balances and the logos, is kept.
    ///
    /// # Errors
    /// Bubbles up I/O errors other than "file not found".
    pub fn invalidate(&self) -> Result<(), SourceError> {
        self.clear_failure()?;
        let entries = match fs::read_dir(&self.dir) {
            Ok(entries) => entries,
            Err(absent) if absent.kind() == ErrorKind::NotFound => return Ok(()),
            Err(failure) => return Err(SourceError::Cache(failure)),
        };
        for entry in entries {
            let path = entry?.path();
            if is_market_entry(&path) {
                fs::remove_file(path)?;
            }
        }
        Ok(())
    }
}

fn served_stale<T>(entry: Entry<T>) -> Cached<T> {
    Cached {
        value: entry.value,
        fetched_at: entry.fetched_at,
        stale: true,
    }
}
