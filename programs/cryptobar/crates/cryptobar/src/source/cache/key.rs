use std::path::Path;

use crate::model::{CoinId, Currency, Range};

const MARKETS: &str = "markets-";
const SERIES: &str = "series-";

pub(super) fn sanitize(key: &str) -> String {
    key.chars()
        .map(|character| {
            if character.is_ascii_alphanumeric() || character == '-' || character == '_' {
                character
            } else {
                '_'
            }
        })
        .take(120)
        .collect()
}

pub(super) fn markets_key(ids: &[CoinId], vs: Currency) -> String {
    let ids = ids.iter().map(CoinId::as_str).collect::<Vec<_>>().join("_");
    format!("{MARKETS}{}-{ids}", vs.as_str())
}

pub(super) fn series_key(id: &CoinId, range: Range, vs: Currency) -> String {
    format!("{SERIES}{}-{id}-{}", vs.as_str(), range.slug())
}

pub(super) fn is_market_entry(path: &Path) -> bool {
    path.extension()
        .is_some_and(|extension| extension == "json")
        && path
            .file_name()
            .and_then(|name| name.to_str())
            .is_some_and(|name| name.starts_with(MARKETS) || name.starts_with(SERIES))
}
