use super::{CoinId, Quote};

pub(crate) fn quote(id: &str) -> Quote {
    Quote {
        id: CoinId::parse(id).unwrap(),
        symbol: "X".to_owned(),
        name: "X".to_owned(),
        price: 1.0,
        change_1h: None,
        change_24h: None,
        change_7d: None,
        sparkline: Vec::new(),
        image: None,
        market_cap: None,
        volume_24h: None,
        rank: None,
        ath: None,
        ath_date: None,
        icon: None,
    }
}
