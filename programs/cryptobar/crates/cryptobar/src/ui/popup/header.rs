use gtk4::prelude::*;
use gtk4::{Align, Box as GtkBox, Orientation};

use super::identity::identity_widget;
use super::widgets::{percent_chip, text};
use crate::model::Quote;
use crate::render::format::PriceFormat;

pub(super) fn header(quote: &Quote, format: PriceFormat) -> GtkBox {
    let texts = GtkBox::new(Orientation::Vertical, 2);
    texts.append(&title(quote));
    texts.append(&text(&format.price(quote.price), "price"));
    texts.append(&changes(quote));

    let header = GtkBox::new(Orientation::Horizontal, 12);
    header.append(&identity_widget(quote, 56));
    header.append(&texts);
    header
}

fn title(quote: &Quote) -> GtkBox {
    let title = GtkBox::new(Orientation::Horizontal, 8);
    title.set_halign(Align::Start);
    title.append(&text(&quote.symbol.to_uppercase(), "symbol"));
    let name = text(&quote.name, "name");
    name.set_valign(Align::Baseline);
    title.append(&name);
    title
}

fn changes(quote: &Quote) -> GtkBox {
    let changes = GtkBox::new(Orientation::Horizontal, 6);
    changes.set_margin_top(4);
    changes.set_halign(Align::Start);
    for (period, change) in [
        ("1h", quote.change_1h),
        ("24h", quote.change_24h),
        ("7d", quote.change_7d),
    ] {
        let cell = GtkBox::new(Orientation::Horizontal, 4);
        cell.append(&text(period, "chip-key"));
        cell.append(&percent_chip(change));
        changes.append(&cell);
    }
    changes
}
