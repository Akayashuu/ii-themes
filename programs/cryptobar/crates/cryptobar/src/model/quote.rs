use serde::{Deserialize, Serialize};

use super::CoinId;

/// Direction of the 24 h change, as shown in the bar.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Trend {
    /// The 24 h change is positive.
    Up,
    /// The 24 h change is negative.
    Down,
    /// No change, or a change that is missing or not finite.
    Flat,
}

impl Trend {
    /// CSS class name of the trend: `up`, `down` or `flat`.
    #[must_use]
    pub fn class(self) -> &'static str {
        match self {
            Self::Up => "up",
            Self::Down => "down",
            Self::Flat => "flat",
        }
    }
}

/// A cryptocurrency quote at a point in time.
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Quote {
    /// Validated CoinGecko id.
    pub id: CoinId,
    /// Ticker symbol as published by the source.
    pub symbol: String,
    /// Human name, such as `Bitcoin`.
    pub name: String,
    /// Current price in the quote currency.
    pub price: f64,
    /// Percent change over the last hour, when the source provides it.
    pub change_1h: Option<f64>,
    /// Percent change over the last 24 hours, when the source provides it.
    pub change_24h: Option<f64>,
    /// Percent change over the last seven days, when the source provides it.
    pub change_7d: Option<f64>,
    /// Prices over the last seven days, oldest first.
    pub sparkline: Vec<f64>,
    /// Official logo URL as provided by the source. Kept in the cache so the
    /// image can be downloaded later, off the critical path of a bar tick.
    #[serde(default)]
    pub image: Option<String>,
    /// Market capitalisation in the quote currency.
    #[serde(default)]
    pub market_cap: Option<f64>,
    /// Volume traded over 24 h in the quote currency.
    #[serde(default)]
    pub volume_24h: Option<f64>,
    /// Rank by market capitalisation, 1 being the highest.
    #[serde(default)]
    pub rank: Option<u32>,
    /// All-time high in the quote currency.
    #[serde(default)]
    pub ath: Option<f64>,
    /// All-time high date, in ISO 8601 as provided by the source.
    #[serde(default)]
    pub ath_date: Option<String>,
    /// Local path of the logo once downloaded. Filled at runtime and never
    /// persisted: a cache path has no business outliving the cache.
    #[serde(skip)]
    pub icon: Option<String>,
}

impl Quote {
    /// Trend shown in the bar, based on the 24 h change.
    /// A missing or non-finite change is treated as flat.
    #[must_use]
    pub fn trend(&self) -> Trend {
        match self.change_24h {
            Some(change) if change.is_finite() && change > 0.0 => Trend::Up,
            Some(change) if change.is_finite() && change < 0.0 => Trend::Down,
            _ => Trend::Flat,
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::model::fixtures;

    #[test]
    fn trend_from_the_24h_change() {
        let trend = |change_24h| {
            Quote {
                change_24h,
                ..fixtures::quote("bitcoin")
            }
            .trend()
        };
        assert_eq!(trend(Some(2.0)), Trend::Up);
        assert_eq!(trend(Some(-2.0)), Trend::Down);
        assert_eq!(trend(Some(0.0)), Trend::Flat);
        assert_eq!(trend(None), Trend::Flat);
        assert_eq!(trend(Some(f64::NAN)), Trend::Flat);
    }
}
