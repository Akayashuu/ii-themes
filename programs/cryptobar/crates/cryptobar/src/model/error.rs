use super::{Currency, Range};

/// Failures to parse a domain value.
#[derive(Debug, thiserror::Error, PartialEq, Eq)]
pub enum ModelError {
    /// The cryptocurrency id is empty once trimmed.
    #[error("the cryptocurrency id is empty")]
    EmptyCoinId,
    /// The id is not a valid CoinGecko id.
    #[error(
        "invalid cryptocurrency id: {0:?} (expected lowercase letters, digits and dashes, \
         like `bitcoin`: search with `cryptobar coins <term>`)"
    )]
    InvalidCoinId(String),
    /// The quote currency is not in the supported list.
    #[error(
        "unsupported currency: {0:?} (supported: {supported})",
        supported = listed(Currency::ALL, Currency::as_str)
    )]
    UnsupportedCurrency(String),
    /// The range is not one of the supported ones.
    #[error(
        "unknown range: {0:?} (expected {expected})",
        expected = listed(Range::ALL, Range::slug)
    )]
    UnknownRange(String),
}

fn listed<T: Copy>(values: &[T], name: fn(T) -> &'static str) -> String {
    values
        .iter()
        .copied()
        .map(name)
        .collect::<Vec<_>>()
        .join(", ")
}
