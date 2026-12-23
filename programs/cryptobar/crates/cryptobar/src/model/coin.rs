use std::fmt;

use serde::{Deserialize, Serialize};

use super::ModelError;

/// Validated CoinGecko id. The constructor is the only way in, which guarantees
/// no unfiltered string can ever reach a URL or a cache path.
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord, Serialize, Deserialize)]
#[serde(try_from = "String")]
pub struct CoinId(String);

impl CoinId {
    /// # Errors
    /// Returns [`ModelError::EmptyCoinId`] when the input is empty once trimmed, and
    /// [`ModelError::InvalidCoinId`] when it holds anything other than lowercase
    /// letters, digits and dashes.
    pub fn parse(raw: &str) -> Result<Self, ModelError> {
        let trimmed = raw.trim().to_ascii_lowercase();
        if trimmed.is_empty() {
            return Err(ModelError::EmptyCoinId);
        }
        let valid = trimmed.chars().all(|character| {
            character.is_ascii_lowercase() || character.is_ascii_digit() || character == '-'
        });
        if !valid || trimmed.starts_with('-') || trimmed.ends_with('-') || trimmed.len() > 64 {
            return Err(ModelError::InvalidCoinId(raw.to_owned()));
        }
        Ok(Self(trimmed))
    }

    /// The id as a string slice.
    #[must_use]
    pub fn as_str(&self) -> &str {
        &self.0
    }

    pub(crate) fn trusted(raw: &'static str) -> Self {
        Self(raw.to_owned())
    }
}

impl TryFrom<String> for CoinId {
    type Error = ModelError;
    fn try_from(value: String) -> Result<Self, Self::Error> {
        Self::parse(&value)
    }
}

impl fmt::Display for CoinId {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn coin_id_accepts_coingecko_ids() {
        assert_eq!(CoinId::parse("bitcoin").unwrap().as_str(), "bitcoin");
        assert_eq!(CoinId::parse("  Bitcoin ").unwrap().as_str(), "bitcoin");
        assert_eq!(
            CoinId::parse("matic-network").unwrap().as_str(),
            "matic-network"
        );
    }

    #[test]
    fn coin_id_rejects_what_is_not_an_id() {
        assert!(matches!(CoinId::parse(""), Err(ModelError::EmptyCoinId)));
        assert!(matches!(CoinId::parse("   "), Err(ModelError::EmptyCoinId)));
        CoinId::parse("bit coin").unwrap_err();
        CoinId::parse("bitcoin;rm -rf /").unwrap_err();
        CoinId::parse("../etc/passwd").unwrap_err();
    }
}
