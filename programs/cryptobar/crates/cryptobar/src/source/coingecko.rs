//! Client of the public CoinGecko API. No key required.

use serde::Deserialize;
use ureq::http::header::RETRY_AFTER;
use ureq::http::{HeaderMap, StatusCode};

use super::{PriceSource, SearchHit, SourceError};
use crate::http::{self, Patience};
use crate::model::{CoinId, Currency, Quote, Range, Series};

const PUBLIC_BASE_URL: &str = "https://api.coingecko.com/api/v3";
const MAX_RESPONSE_BYTES: u64 = 1024 * 1024;

/// Client of the public CoinGecko API.
#[derive(Debug)]
pub struct CoinGecko {
    base_url: String,
    agent: ureq::Agent,
}

impl Default for CoinGecko {
    fn default() -> Self {
        Self::new()
    }
}

impl CoinGecko {
    /// Default client. `CRYPTOBAR_API_BASE` allows targeting another instance,
    /// which is what makes the end-to-end tests hermetic.
    #[must_use]
    pub fn new() -> Self {
        Self::with_base_url(http::base_url("CRYPTOBAR_API_BASE", PUBLIC_BASE_URL))
    }

    fn with_base_url(base_url: String) -> Self {
        Self {
            base_url,
            agent: http::agent(Patience::ESSENTIAL),
        }
    }

    fn markets_url(&self, ids: &[CoinId], vs: Currency) -> String {
        let joined = ids
            .iter()
            .map(CoinId::as_str)
            .collect::<Vec<_>>()
            .join("%2C");
        format!(
            "{}/coins/markets?vs_currency={}&ids={}\
             &price_change_percentage=1h%2C24h%2C7d&sparkline=true&precision=full",
            self.base_url,
            vs.as_str(),
            joined
        )
    }

    fn chart_url(&self, id: &CoinId, range: Range, vs: Currency) -> String {
        format!(
            "{}/coins/{}/market_chart?vs_currency={}&days={}",
            self.base_url,
            id.as_str(),
            vs.as_str(),
            range.days()
        )
    }

    fn search_url(&self, term: &str) -> String {
        let encoded: String = term
            .chars()
            .filter(|character| {
                character.is_ascii_alphanumeric() || *character == '-' || *character == ' '
            })
            .map(|character| if character == ' ' { '+' } else { character })
            .take(64)
            .collect();
        format!("{}/search?query={encoded}", self.base_url)
    }

    fn get(&self, url: &str) -> Result<String, SourceError> {
        let response = self
            .agent
            .get(url)
            .config()
            .http_status_as_error(false)
            .build()
            .call()?;
        let status = response.status();
        if status == StatusCode::TOO_MANY_REQUESTS {
            return Err(SourceError::RateLimited {
                retry_after: retry_after(response.headers()),
            });
        }
        if !status.is_success() {
            return Err(SourceError::Status(status.as_u16()));
        }
        Ok(http::text(response, MAX_RESPONSE_BYTES)?)
    }
}

fn retry_after(headers: &HeaderMap) -> Option<u64> {
    headers.get(RETRY_AFTER)?.to_str().ok()?.trim().parse().ok()
}

#[derive(Deserialize)]
struct RawSparkline {
    #[serde(default)]
    price: Vec<Option<f64>>,
}

impl RawSparkline {
    fn prices(self) -> Vec<f64> {
        self.price
            .into_iter()
            .flatten()
            .filter(|price| price.is_finite())
            .collect()
    }
}

#[derive(Deserialize)]
struct RawMarket {
    id: String,
    #[serde(default)]
    symbol: String,
    #[serde(default)]
    name: Option<String>,
    #[serde(default)]
    current_price: Option<f64>,
    #[serde(default)]
    price_change_percentage_1h_in_currency: Option<f64>,
    #[serde(default)]
    price_change_percentage_24h_in_currency: Option<f64>,
    #[serde(default)]
    price_change_percentage_7d_in_currency: Option<f64>,
    #[serde(default)]
    sparkline_in_7d: Option<RawSparkline>,
    #[serde(default)]
    image: Option<String>,
    #[serde(default)]
    market_cap: Option<f64>,
    #[serde(default)]
    total_volume: Option<f64>,
    #[serde(default)]
    market_cap_rank: Option<u32>,
    #[serde(default)]
    ath: Option<f64>,
    #[serde(default)]
    ath_date: Option<String>,
}

impl RawMarket {
    fn into_quote(self) -> Option<Quote> {
        let id = CoinId::parse(&self.id).ok()?;
        let price = self.current_price.filter(|price| price.is_finite())?;
        let symbol = self.symbol.to_ascii_uppercase();
        Some(Quote {
            id,
            name: self.name.unwrap_or_else(|| symbol.clone()),
            symbol,
            price,
            change_1h: self.price_change_percentage_1h_in_currency,
            change_24h: self.price_change_percentage_24h_in_currency,
            change_7d: self.price_change_percentage_7d_in_currency,
            sparkline: self.sparkline_in_7d.map_or_default(RawSparkline::prices),
            image: self.image.filter(|url| !url.trim().is_empty()),
            market_cap: self.market_cap.filter(|value| is_positive(*value)),
            volume_24h: self
                .total_volume
                .filter(|value| value.is_finite() && *value >= 0.0),
            rank: self.market_cap_rank,
            ath: self.ath.filter(|value| is_positive(*value)),
            ath_date: self.ath_date.filter(|date| !date.trim().is_empty()),
            icon: None,
        })
    }
}

fn is_positive(value: f64) -> bool {
    value.is_finite() && value > 0.0
}

/// Converts a `/coins/markets` response. Unusable entries (invalid id, missing
/// price) are skipped rather than failing the whole batch.
///
/// # Errors
/// Returns [`SourceError::Decode`] when the response is not the expected JSON
/// array.
fn parse_markets(raw: &str) -> Result<Vec<Quote>, SourceError> {
    let entries: Vec<RawMarket> = serde_json::from_str(raw)?;
    Ok(entries
        .into_iter()
        .filter_map(RawMarket::into_quote)
        .collect())
}

#[derive(Deserialize)]
struct RawChart {
    #[serde(default)]
    prices: Vec<(f64, f64)>,
}

/// Converts a `/coins/{id}/market_chart` response.
///
/// # Errors
/// [`SourceError::Decode`] when the JSON is unreadable, [`SourceError::EmptySeries`]
/// when the series is empty.
fn parse_market_chart(id: &CoinId, range: Range, raw: &str) -> Result<Series, SourceError> {
    let chart: RawChart = serde_json::from_str(raw)?;
    let points: Vec<f64> = chart
        .prices
        .into_iter()
        .map(|(_, price)| price)
        .filter(|price| price.is_finite())
        .collect();
    if points.is_empty() {
        return Err(SourceError::EmptySeries(id.clone()));
    }
    Ok(Series {
        id: id.clone(),
        range,
        points,
    })
}

#[derive(Deserialize)]
struct RawSearch {
    #[serde(default)]
    coins: Vec<RawSearchCoin>,
}

#[derive(Deserialize)]
struct RawSearchCoin {
    id: String,
    #[serde(default)]
    symbol: String,
    #[serde(default)]
    name: String,
    #[serde(default)]
    thumb: Option<String>,
    #[serde(default)]
    large: Option<String>,
}

fn parse_search(raw: &str) -> Result<Vec<SearchHit>, SourceError> {
    let parsed: RawSearch = serde_json::from_str(raw)?;
    Ok(parsed
        .coins
        .into_iter()
        .filter_map(|coin| {
            Some(SearchHit {
                id: CoinId::parse(&coin.id).ok()?,
                symbol: coin.symbol.to_ascii_uppercase(),
                name: coin.name,
                image: coin.large.or(coin.thumb),
                icon: None,
            })
        })
        .collect())
}

impl PriceSource for CoinGecko {
    fn markets(&self, ids: &[CoinId], vs: Currency) -> Result<Vec<Quote>, SourceError> {
        parse_markets(&self.get(&self.markets_url(ids, vs))?)
    }

    fn series(&self, id: &CoinId, range: Range, vs: Currency) -> Result<Series, SourceError> {
        parse_market_chart(id, range, &self.get(&self.chart_url(id, range, vs))?)
    }

    fn search(&self, term: &str) -> Result<Vec<SearchHit>, SourceError> {
        parse_search(&self.get(&self.search_url(term))?)
    }
}

#[cfg(test)]
mod tests {
    use ureq::http::HeaderValue;

    use super::*;

    const MARKETS: &str = include_str!("../../tests/fixtures/markets.json");
    const DEGRADED: &str = include_str!("../../tests/fixtures/markets_degraded.json");
    const CHART: &str = include_str!("../../tests/fixtures/market_chart.json");

    #[test]
    fn parse_markets_reads_a_nominal_response() {
        let quotes = parse_markets(MARKETS).unwrap();
        assert_eq!(quotes.len(), 2);
        let btc = quotes.first().unwrap();
        assert_eq!(btc.id.as_str(), "bitcoin");
        assert_eq!(btc.name, "Bitcoin");
        assert!((btc.price - 108_420.0).abs() < f64::EPSILON);
        assert_eq!(btc.change_24h, Some(2.14));
        assert_eq!(btc.sparkline.len(), 20);
    }

    #[test]
    fn parse_markets_tolerates_a_degraded_response() {
        let quotes = parse_markets(DEGRADED).unwrap();
        assert_eq!(quotes.len(), 2);
        let btc = quotes.first().unwrap();
        assert_eq!(btc.change_24h, None);
        assert_eq!(btc.sparkline.len(), 0);
        let doge = &quotes[1];
        assert_eq!(doge.name, "DOGE");
    }

    #[test]
    fn parse_markets_rejects_json_that_is_not_an_array() {
        assert!(matches!(parse_markets("{}"), Err(SourceError::Decode(_))));
        assert!(matches!(
            parse_markets("not json"),
            Err(SourceError::Decode(_))
        ));
    }

    #[test]
    fn parse_markets_skips_entries_without_a_valid_id() {
        let raw = r#"[{"id": "bit coin", "symbol": "x", "current_price": 1.0}]"#;
        assert_eq!(parse_markets(raw).unwrap().len(), 0);
    }

    #[test]
    fn parse_market_chart_extracts_the_prices_in_order() {
        let id = CoinId::parse("bitcoin").unwrap();
        let series = parse_market_chart(&id, Range::H24, CHART).unwrap();
        assert_eq!(series.points.len(), 4);
        assert!((series.points.last().copied().unwrap() - 108_420.0).abs() < f64::EPSILON);
        assert_eq!(series.range, Range::H24);
    }

    #[test]
    fn parse_market_chart_rejects_an_empty_series() {
        let id = CoinId::parse("bitcoin").unwrap();
        let raw = r#"{"prices": []}"#;
        assert!(matches!(
            parse_market_chart(&id, Range::H24, raw),
            Err(SourceError::EmptySeries(_))
        ));
    }

    #[test]
    fn the_markets_url_encodes_the_parameters_correctly() {
        let gecko = CoinGecko::with_base_url("https://example.test/api/v3".to_owned());
        let ids = [
            CoinId::parse("bitcoin").unwrap(),
            CoinId::parse("ethereum").unwrap(),
        ];
        let url = gecko.markets_url(&ids, Currency::Eur);
        assert!(url.starts_with("https://example.test/api/v3/coins/markets?"));
        assert!(url.contains("ids=bitcoin%2Cethereum"));
        assert!(url.contains("vs_currency=eur"));
        assert!(url.contains("sparkline=true"));
    }

    #[test]
    fn a_wait_asked_by_the_api_is_read_when_it_is_a_number_of_seconds() {
        let asked = |value: &'static str| {
            retry_after(&HeaderMap::from_iter([(
                RETRY_AFTER,
                HeaderValue::from_static(value),
            )]))
        };
        assert_eq!(asked("120"), Some(120));
        assert_eq!(asked("Wed, 21 Oct 2026 07:28:00 GMT"), None);
        assert_eq!(retry_after(&HeaderMap::new()), None);
    }

    #[test]
    fn the_search_url_filters_the_dangerous_characters() {
        let gecko = CoinGecko::with_base_url("https://example.test/api/v3".to_owned());
        let url = gecko.search_url("sol&query=../../etc");
        assert!(!url.contains('&'));
        assert!(!url.contains(".."));
        assert!(url.contains("query=solqueryetc"));
    }
}
