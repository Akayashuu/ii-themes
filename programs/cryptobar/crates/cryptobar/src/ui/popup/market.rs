use gtk4::prelude::*;
use gtk4::{Box as GtkBox, Orientation};

use super::widgets::{amount, card, expanding, text, trend_class};
use crate::model::Quote;
use crate::render::format::{PriceFormat, percent};

struct Figure {
    name: &'static str,
    value: String,
    class: &'static str,
}

impl Figure {
    fn neutral(name: &'static str, value: String) -> Self {
        Self {
            name,
            value,
            class: trend_class(None),
        }
    }

    fn row(&self) -> GtkBox {
        let row = GtkBox::new(Orientation::Horizontal, 8);
        row.append(&expanding(text(self.name, "muted")));
        let value = amount(&self.value);
        value.add_css_class(self.class);
        row.append(&value);
        row
    }
}

pub(super) fn market_card(quote: &Quote, format: PriceFormat) -> Option<GtkBox> {
    let figures = figures(quote, format);
    if figures.is_empty() {
        return None;
    }
    let card = card(8);
    card.append(&text("MARKET", "title"));
    for figure in &figures {
        card.append(&figure.row());
    }
    Some(card)
}

fn figures(quote: &Quote, format: PriceFormat) -> Vec<Figure> {
    [
        quote
            .rank
            .map(|rank| Figure::neutral("Rank", format!("#{rank}"))),
        quote
            .market_cap
            .map(|cap| Figure::neutral("Market cap", format.compact(cap))),
        quote
            .volume_24h
            .map(|volume| Figure::neutral("24 h volume", format.compact(volume))),
        all_time_high(quote, format),
    ]
    .into_iter()
    .flatten()
    .collect()
}

fn all_time_high(quote: &Quote, format: PriceFormat) -> Option<Figure> {
    let ath = quote.ath.filter(|ath| *ath > 0.0)?;
    let gap = Some((quote.price - ath) / ath * 100.0);
    let date = quote
        .ath_date
        .as_deref()
        .and_then(|date| date.get(..10))
        .map_or_else(String::new, |date| format!(" · {date}"));
    Some(Figure {
        name: "All-time high",
        value: format!("{}  ({}){date}", format.price(ath), percent(gap)),
        class: trend_class(gap),
    })
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::model::{Currency, Decimals, fixtures};

    #[test]
    fn a_quote_shows_only_the_figures_it_carries() {
        let format = PriceFormat {
            currency: Currency::Usd,
            decimals: Decimals::Auto,
        };
        let bare = fixtures::quote("bitcoin");
        assert_eq!(figures(&bare, format).len(), 0);
        let ranked = Quote {
            rank: Some(1),
            ath: Some(2.0),
            ath_date: Some("2026-10-06T00:00:00Z".to_owned()),
            ..bare
        };
        let shown = figures(&ranked, format);
        let names: Vec<_> = shown.iter().map(|figure| figure.name).collect();
        assert_eq!(names, ["Rank", "All-time high"]);
        let high = shown.last().unwrap();
        assert_eq!(high.class, "down");
        assert!(high.value.ends_with("· 2026-10-06"), "{}", high.value);
    }
}
