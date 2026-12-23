use std::collections::BTreeMap;

use super::ink::Ink;
use super::markup::Markup;
use super::payload::{AlertRow, Module};
use super::rows::rows;
use super::summary::summary;
use super::tooltip::tooltip;
use crate::alerts::{self, Trigger};
use crate::config::Config;
use crate::model::{CoinId, Quote};
use crate::portfolio;
use crate::render::{badge, format, sparkline};

/// What the bar shows at one instant.
#[derive(Debug, Clone, Copy)]
pub struct Snapshot<'data> {
    /// Every quote, in the order of the configuration.
    pub quotes: &'data [Quote],
    /// Index of the quote on display. Out of bounds, the first one is shown.
    pub active: usize,
    /// How to display them.
    pub config: &'data Config,
    /// Whether the quotes outlived their refresh interval.
    pub stale: bool,
    /// Balance of the watched addresses, per cryptocurrency.
    pub onchain: &'data BTreeMap<CoinId, f64>,
}

/// Builds the module of a bar.
#[must_use]
pub fn render(snapshot: &Snapshot<'_>, markup: Markup) -> Module {
    let Some(quote) = snapshot
        .quotes
        .get(snapshot.active)
        .or_else(|| snapshot.quotes.first())
    else {
        return without_data(snapshot.stale);
    };

    let ink = Ink::new(snapshot.config, markup);
    let triggers = alerts::evaluate(snapshot.config, snapshot.quotes);
    let wallet = portfolio::compute(snapshot.quotes, snapshot.onchain);
    let badge = badge::of(&quote.symbol);
    let symbol = ink.symbol(&quote.symbol);
    let price = ink.price(quote.price);
    let percent = ink.percent(quote.change_24h);
    let sparkline = if snapshot.config.sparkline {
        sparkline::sparkline(&quote.sparkline, snapshot.config.sparkline_width)
    } else {
        String::new()
    };

    Module {
        text: [&symbol, &price, &sparkline, &percent]
            .into_iter()
            .filter(|part| !part.is_empty())
            .map(String::as_str)
            .collect::<Vec<_>>()
            .join(" "),
        tooltip: tooltip(snapshot, wallet.as_ref(), &triggers, ink),
        class: class(quote, snapshot.stale, &triggers),
        symbol,
        price,
        percent,
        sparkline,
        trend: quote.trend().class(),
        stale: snapshot.stale,
        icon: quote.icon.clone().unwrap_or_default(),
        glyph: badge.glyph,
        color: badge.color,
        foreground: badge.foreground,
        coins: rows(snapshot, ink),
        alerts: triggers.iter().map(|trigger| alert(trigger, ink)).collect(),
        portfolio: wallet.map(|wallet| summary(&wallet, ink)),
    }
}

fn without_data(stale: bool) -> Module {
    Module {
        text: format!("crypto {}", format::MISSING),
        tooltip: "No data available".to_owned(),
        class: "error".to_owned(),
        symbol: format::MISSING.to_owned(),
        price: String::new(),
        percent: String::new(),
        sparkline: String::new(),
        trend: "error",
        stale,
        icon: String::new(),
        glyph: "●".to_owned(),
        color: "#8d99ae".to_owned(),
        foreground: "#ffffff".to_owned(),
        coins: Vec::new(),
        alerts: Vec::new(),
        portfolio: None,
    }
}

fn alert(trigger: &Trigger, ink: Ink) -> AlertRow {
    AlertRow {
        symbol: ink.text(&trigger.symbol),
        kind: trigger.kind.slug(),
        title: ink.text(&trigger.title),
        body: ink.text(&trigger.body),
    }
}

fn class(quote: &Quote, stale: bool, triggers: &[Trigger]) -> String {
    let mut class = quote.trend().class().to_owned();
    if stale {
        class.push_str(" stale");
    }
    if !triggers.is_empty() {
        class.push_str(" alert");
    }
    class
}

#[cfg(test)]
mod tests {
    use super::Markup;
    use crate::render::waybar::fixtures::{quote, render, render_stale};

    #[test]
    fn the_text_holds_symbol_price_and_change() {
        let module = render(&[quote("btc", 42_000.0, Some(1.5))], 0, Markup::Pango);
        assert!(module.text.contains("BTC"));
        assert!(module.text.contains("42"));
        assert!(module.text.contains("1.5"), "text: {}", module.text);
    }

    #[test]
    fn the_class_follows_the_trend() {
        assert_eq!(
            render(&[quote("btc", 1.0, Some(1.0))], 0, Markup::Pango).class,
            "up"
        );
        assert_eq!(
            render(&[quote("btc", 1.0, Some(-1.0))], 0, Markup::Pango).class,
            "down"
        );
    }

    #[test]
    fn the_stale_state_joins_the_class_and_the_tooltip() {
        let module = render_stale(&[quote("btc", 1.0, Some(1.0))], 0, Markup::Pango);
        assert!(module.class.contains("stale"));
        assert!(module.tooltip.contains("stale"));
    }

    #[test]
    fn an_empty_list_yields_an_error_module_not_a_panic() {
        let module = render(&[], 0, Markup::Pango);
        assert_eq!(module.class, "error");
    }

    #[test]
    fn an_out_of_bounds_index_falls_back_to_the_first_quote() {
        let module = render(&[quote("btc", 1.0, Some(1.0))], 9, Markup::Pango);
        assert!(module.text.contains("BTC"));
    }

    #[test]
    fn the_tooltip_marks_the_active_quote() {
        let quotes = vec![quote("btc", 1.0, Some(1.0)), quote("eth", 2.0, Some(1.0))];
        let tooltip = render(&quotes, 1, Markup::Pango).tooltip;
        let second = tooltip.lines().nth(1).unwrap();
        assert!(second.starts_with('▸'));
    }

    #[test]
    fn the_output_is_json_on_a_single_line() {
        let line = render(&[quote("btc", 1.0, Some(1.0))], 0, Markup::Pango)
            .to_line()
            .unwrap();
        assert_eq!(line.lines().count(), 1);
        assert!(line.starts_with('{'));
    }
}
