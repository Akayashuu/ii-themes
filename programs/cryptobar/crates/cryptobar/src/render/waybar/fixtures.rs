use std::collections::BTreeMap;

use super::markup::Markup;
use super::module::{self, Snapshot};
use super::payload::Module;
use crate::config::Config;
use crate::model::{Quote, fixtures};

pub(super) fn quote(symbol: &str, price: f64, change_24h: Option<f64>) -> Quote {
    Quote {
        symbol: symbol.to_owned(),
        name: symbol.to_owned(),
        price,
        change_1h: Some(0.5),
        change_24h,
        change_7d: Some(-2.0),
        sparkline: vec![1.0, 2.0, 3.0, 2.0],
        ..fixtures::quote("bitcoin")
    }
}

pub(super) fn render(quotes: &[Quote], active: usize, markup: Markup) -> Module {
    module(quotes, active, false, markup)
}

pub(super) fn render_stale(quotes: &[Quote], active: usize, markup: Markup) -> Module {
    module(quotes, active, true, markup)
}

fn module(quotes: &[Quote], active: usize, stale: bool, markup: Markup) -> Module {
    module::render(
        &Snapshot {
            quotes,
            active,
            config: &Config::parse("coins = [\"bitcoin\", \"ethereum\"]").unwrap(),
            stale,
            onchain: &BTreeMap::new(),
        },
        markup,
    )
}
