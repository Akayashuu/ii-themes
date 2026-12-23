use super::markup::Markup;
use crate::config::Config;
use crate::render::format::{self, PriceFormat};

/// Writes the values of a module: formatted for the reader, escaped for the bar.
#[derive(Debug, Clone, Copy)]
pub(super) struct Ink {
    markup: Markup,
    prices: PriceFormat,
}

impl Ink {
    pub(super) fn new(config: &Config, markup: Markup) -> Self {
        Self {
            markup,
            prices: config.price_format(),
        }
    }

    pub(super) fn text(self, raw: &str) -> String {
        self.markup.escape(raw)
    }

    pub(super) fn symbol(self, raw: &str) -> String {
        self.text(&raw.to_uppercase())
    }

    pub(super) fn price(self, value: f64) -> String {
        self.text(&self.prices.price(value))
    }

    pub(super) fn percent(self, change: Option<f64>) -> String {
        self.text(&format::percent(change))
    }

    pub(super) fn quantity(self, held: f64) -> String {
        self.text(&format::quantity(held))
    }

    pub(super) fn bold(self, written: &str) -> String {
        self.markup.bold(written)
    }

    pub(super) fn italic(self, written: &str) -> String {
        self.markup.italic(written)
    }
}
