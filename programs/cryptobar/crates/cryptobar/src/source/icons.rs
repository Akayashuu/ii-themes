//! Official cryptocurrency logos, downloaded once then served from disk.
//!
//! The source hands the image URL over with every quote. It is fetched off the
//! critical path, never during a bar tick, and filed in the cache under the
//! coin id. The sizes are modest (about ten kilobytes) and the download happens
//! only once.

use std::fs;
use std::io;
use std::path::{Path, PathBuf};

use crate::files;
use crate::http::{self, Patience};
use crate::model::Quote;

const IMAGE_HOST: &str = "https://coin-images.coingecko.com/";
const MAX_ICON_BYTES: u64 = 256 * 1024;
const PNG_MAGIC: &[u8] = &[0x89, b'P', b'N', b'G', 0x0d, 0x0a, 0x1a, 0x0a];

/// Failures to download a cryptocurrency logo.
#[derive(Debug, thiserror::Error)]
pub enum IconError {
    /// The logo could not be downloaded.
    #[error("could not download the logo of {id}")]
    Transport {
        /// Cryptocurrency whose logo was requested.
        id: String,
        /// The HTTP failure.
        #[source]
        source: ureq::Error,
    },
    /// The downloaded file does not start with the PNG signature.
    #[error("the logo of {id} is not a PNG file")]
    NotPng {
        /// Cryptocurrency whose logo was requested.
        id: String,
    },
    /// The logo could not be written to the cache.
    #[error("could not store the logo of {id}")]
    Store {
        /// Cryptocurrency whose logo was requested.
        id: String,
        /// The I/O failure.
        #[source]
        source: io::Error,
    },
}

/// The logos on disk, and the client that completes them.
#[derive(Debug)]
pub struct Icons {
    dir: PathBuf,
    agent: ureq::Agent,
}

impl Icons {
    /// Logos stored under `cache_dir`.
    #[must_use]
    pub fn new(cache_dir: &Path) -> Self {
        Self {
            dir: cache_dir.join("icons"),
            agent: http::agent(Patience::DECORATIVE),
        }
    }

    fn path(&self, id: &str) -> PathBuf {
        self.dir.join(format!("{id}.png"))
    }

    fn cached(&self, id: &str) -> Option<String> {
        let file = self.path(id);
        if file.is_file() {
            file.to_str().map(ToOwned::to_owned)
        } else {
            None
        }
    }

    /// Fills [`Quote::icon`] in for every quote whose logo is already cached.
    /// Never touches the network: callable from a bar tick.
    pub fn attach(&self, quotes: &mut [Quote]) {
        for quote in quotes {
            quote.icon = self.cached(quote.id.as_str());
        }
    }

    /// Downloads the missing logos, then fills [`Quote::icon`] in.
    ///
    /// A logo that cannot be downloaded leaves its quote on the badge: the
    /// display is degraded, not wrong. The failures are returned so the caller
    /// can report them; they never abort the refresh. Only call it where a few
    /// hundred milliseconds go unnoticed: `--watch` mode, `refresh`, the window.
    #[must_use]
    pub fn fetch_missing(&self, quotes: &mut [Quote]) -> Vec<IconError> {
        let mut failures = Vec::new();
        for quote in quotes {
            match self.ensure(quote.id.as_str(), quote.image.as_deref()) {
                Ok(icon) => quote.icon = icon,
                Err(failure) => failures.push(failure),
            }
        }
        failures
    }

    /// Path of a cryptocurrency logo, downloaded when needed. `Ok(None)` when
    /// the logo is not cached and its URL is missing or off the allowed domain.
    ///
    /// # Errors
    /// Fails when the logo has to be downloaded and cannot be, or cannot be
    /// stored.
    pub fn ensure(&self, id: &str, url: Option<&str>) -> Result<Option<String>, IconError> {
        if let Some(icon) = self.cached(id) {
            return Ok(Some(icon));
        }
        let Some(url) = url.filter(|url| url.starts_with(IMAGE_HOST)) else {
            return Ok(None);
        };
        self.store(id, &self.download(id, url)?)?;
        Ok(self.cached(id))
    }

    fn download(&self, id: &str, url: &str) -> Result<Vec<u8>, IconError> {
        let image = self
            .agent
            .get(url)
            .call()
            .and_then(|response| http::bytes(response, MAX_ICON_BYTES))
            .map_err(|source| IconError::Transport {
                id: id.to_owned(),
                source,
            })?;
        if image.starts_with(PNG_MAGIC) {
            Ok(image)
        } else {
            Err(IconError::NotPng { id: id.to_owned() })
        }
    }

    fn store(&self, id: &str, image: &[u8]) -> Result<(), IconError> {
        fs::create_dir_all(&self.dir)
            .and_then(|()| files::replace(&self.path(id), image))
            .map_err(|source| IconError::Store {
                id: id.to_owned(),
                source,
            })
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::model::fixtures;

    #[test]
    fn an_already_present_logo_is_attached_without_network() {
        let cache = tempfile::tempdir().unwrap();
        let icons = Icons::new(cache.path());
        icons.store("bitcoin", PNG_MAGIC).unwrap();

        let mut quotes = [fixtures::quote("bitcoin"), fixtures::quote("ethereum")];
        icons.attach(&mut quotes);

        assert!(quotes[0].icon.is_some());
        assert!(quotes[1].icon.is_none());
    }

    #[test]
    fn a_url_off_the_allowed_domain_is_ignored() {
        let cache = tempfile::tempdir().unwrap();
        let icons = Icons::new(cache.path());
        let hostile = icons.ensure("bitcoin", Some("https://example.invalid/logo.png"));
        assert!(hostile.unwrap().is_none());
        assert!(!icons.path("bitcoin").exists());
    }
}
