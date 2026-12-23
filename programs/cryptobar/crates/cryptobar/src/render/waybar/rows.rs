use super::ink::Ink;
use super::module::Snapshot;
use super::payload::CoinRow;
use super::series::normalize;
use crate::model::Quote;
use crate::render::badge;

pub(super) fn rows(snapshot: &Snapshot<'_>, ink: Ink) -> Vec<CoinRow> {
    snapshot
        .quotes
        .iter()
        .enumerate()
        .map(|(index, quote)| row(quote, index == snapshot.active, ink))
        .collect()
}

fn row(quote: &Quote, active: bool, ink: Ink) -> CoinRow {
    let badge = badge::of(&quote.symbol);
    CoinRow {
        symbol: ink.symbol(&quote.symbol),
        name: ink.text(&quote.name),
        price: ink.price(quote.price),
        change_1h: ink.percent(quote.change_1h),
        change_24h: ink.percent(quote.change_24h),
        change_7d: ink.percent(quote.change_7d),
        trend: quote.trend().class(),
        series: normalize(&quote.sparkline),
        active,
        icon: quote.icon.clone().unwrap_or_default(),
        glyph: badge.glyph,
        color: badge.color,
        foreground: badge.foreground,
    }
}

#[cfg(test)]
mod tests {
    use crate::render::waybar::Markup;
    use crate::render::waybar::fixtures::{quote, render};

    #[test]
    fn the_structured_fields_come_with_the_text() {
        let module = render(&[quote("btc", 42_000.0, Some(1.5))], 0, Markup::None);
        assert_eq!(module.symbol, "BTC");
        assert!(module.price.contains("42"));
        assert!(module.percent.contains("1.5"));
        assert_ne!(module.sparkline.len(), 0);
        assert_eq!(
            module.text,
            format!(
                "{} {} {} {}",
                module.symbol, module.price, module.sparkline, module.percent
            )
        );
    }

    #[test]
    fn every_quote_yields_a_structured_row() {
        let quotes = vec![
            quote("btc", 42_000.0, Some(1.5)),
            quote("eth", 2_000.0, Some(-1.0)),
        ];
        let module = render(&quotes, 1, Markup::None);
        let [first, second] = module.coins.as_slice() else {
            panic!("expected two quotes, got {}", module.coins.len());
        };
        assert_eq!(first.symbol, "BTC");
        assert!(!first.active);
        assert!(second.active);
        assert_eq!(second.trend, "down");
        assert_eq!(module.trend, "down");
    }
}
