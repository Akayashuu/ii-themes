use std::str::FromStr;

use serde::{Deserialize, Serialize};

use super::{CoinId, ModelError};

/// Time window of a price series.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Serialize, Deserialize)]
pub enum Range {
    /// The last hour.
    H1,
    /// The last 24 hours.
    H24,
    /// The last seven days.
    D7,
    /// The last 30 days.
    D30,
    /// The last year.
    Y1,
}

impl Range {
    /// Every range, from the shortest to the longest.
    pub const ALL: &[Self] = &[Self::H1, Self::H24, Self::D7, Self::D30, Self::Y1];

    /// Value of the CoinGecko API `days` parameter.
    #[must_use]
    pub fn days(self) -> &'static str {
        match self {
            Self::H1 => "0.0417",
            Self::H24 => "1",
            Self::D7 => "7",
            Self::D30 => "30",
            Self::Y1 => "365",
        }
    }

    /// Short lowercase name such as `24h`, shown to the user and used in keys
    /// and file names.
    #[must_use]
    pub fn slug(self) -> &'static str {
        match self {
            Self::H1 => "1h",
            Self::H24 => "24h",
            Self::D7 => "7d",
            Self::D30 => "30d",
            Self::Y1 => "1y",
        }
    }

    /// Time span covered by the range, in minutes. Used to date a point of the
    /// curve: series carry values only, no timestamps.
    #[must_use]
    pub fn span_minutes(self) -> f64 {
        match self {
            Self::H1 => 60.0,
            Self::H24 => 1_440.0,
            Self::D7 => 10_080.0,
            Self::D30 => 43_200.0,
            Self::Y1 => 525_600.0,
        }
    }
}

impl FromStr for Range {
    type Err = ModelError;
    fn from_str(s: &str) -> Result<Self, Self::Err> {
        match s.trim().to_ascii_lowercase().as_str() {
            "1h" => Ok(Self::H1),
            "24h" | "1d" => Ok(Self::H24),
            "7d" | "1w" => Ok(Self::D7),
            "30d" | "1m" => Ok(Self::D30),
            "1y" | "365d" => Ok(Self::Y1),
            other => Err(ModelError::UnknownRange(other.to_owned())),
        }
    }
}

/// Price series for a given range, ordered from oldest to newest.
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Series {
    /// Cryptocurrency the points belong to.
    pub id: CoinId,
    /// Window the points cover.
    pub range: Range,
    /// Prices, oldest first, in the quote currency.
    pub points: Vec<f64>,
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn range_parses_and_exposes_its_days() {
        assert_eq!("7d".parse::<Range>().unwrap(), Range::D7);
        assert_eq!("24H".parse::<Range>().unwrap(), Range::H24);
        assert_eq!(Range::H1.days(), "0.0417");
        assert_eq!(Range::Y1.days(), "365");
        "42d".parse::<Range>().unwrap_err();
    }
}
