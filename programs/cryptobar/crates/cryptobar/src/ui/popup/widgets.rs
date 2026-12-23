use gtk4::prelude::*;
use gtk4::{Align, Box as GtkBox, Button, DropDown, Entry, Label, Orientation};

use super::identity::css_key;
use crate::model::{CoinId, Quote};
use crate::render::format;

const SYMBOL_WIDTH: i32 = 56;

pub(super) fn clear(container: &GtkBox) {
    while let Some(child) = container.first_child() {
        container.remove(&child);
    }
}

pub(super) fn card(spacing: i32) -> GtkBox {
    let card = GtkBox::new(Orientation::Vertical, spacing);
    card.add_css_class("card");
    card
}

pub(super) fn wide_row() -> GtkBox {
    let row = GtkBox::new(Orientation::Horizontal, 10);
    row.add_css_class("wrow");
    row
}

pub(super) fn text(content: &str, class: &str) -> Label {
    let label = Label::new(Some(content));
    label.add_css_class(class);
    label.set_xalign(0.0);
    label
}

pub(super) fn expanding(label: Label) -> Label {
    label.set_hexpand(true);
    label
}

pub(super) fn amount(content: &str) -> Label {
    let label = Label::new(Some(content));
    label.set_xalign(1.0);
    label
}

pub(super) fn symbol_text(symbol: &str) -> Label {
    let label = text(symbol, "rowsym");
    label.set_size_request(SYMBOL_WIDTH, -1);
    label
}

pub(super) fn dot(symbol: &str) -> Label {
    let dot = text("●", "dot");
    dot.add_css_class(&format!("dot-{}", css_key(symbol)));
    dot
}

pub(super) fn percent_chip(change: Option<f64>) -> Label {
    let chip = Label::new(Some(&format::percent(change)));
    chip.add_css_class("chip");
    chip.add_css_class(trend_class(change));
    chip.set_valign(Align::Center);
    chip
}

pub(super) fn trend_class(change: Option<f64>) -> &'static str {
    match change {
        Some(change) if change > 0.0 => "up",
        Some(change) if change < 0.0 => "down",
        Some(_) | None => "flat",
    }
}

pub(super) fn remove_button(tooltip: &str, remove: impl Fn() + 'static) -> Button {
    let button = action("✕", "ghost", remove);
    button.set_tooltip_text(Some(tooltip));
    button
}

pub(super) fn add_button(caption: &str, add: impl Fn() + 'static) -> Button {
    action(caption, "add", add)
}

pub(super) fn pill(caption: &str, press: impl Fn() + 'static) -> Button {
    action(caption, "range", press)
}

fn action(caption: &str, class: &str, act: impl Fn() + 'static) -> Button {
    let button = Button::with_label(caption);
    button.add_css_class(class);
    button.set_valign(Align::Center);
    button.connect_clicked(move |_| act());
    button
}

pub(super) fn entry(placeholder: &str, width_chars: i32) -> Entry {
    let entry = Entry::new();
    entry.set_placeholder_text(Some(placeholder));
    entry.set_width_chars(width_chars);
    entry
}

pub(super) fn dropdown(captions: &[String]) -> DropDown {
    let captions: Vec<&str> = captions.iter().map(String::as_str).collect();
    let dropdown = DropDown::from_strings(&captions);
    dropdown.set_valign(Align::Center);
    dropdown
}

pub(super) fn picked<'options, T>(
    dropdown: &DropDown,
    options: &'options [T],
) -> Option<&'options T> {
    usize::try_from(dropdown.selected())
        .ok()
        .and_then(|index| options.get(index))
}

pub(super) fn select<T: PartialEq>(dropdown: &DropDown, options: &[T], current: &T) {
    let position = options
        .iter()
        .position(|option| option == current)
        .and_then(|index| u32::try_from(index).ok())
        .unwrap_or(gtk4::INVALID_LIST_POSITION);
    dropdown.set_selected(position);
}

pub(super) fn symbol_of(id: &CoinId, quotes: &[Quote]) -> String {
    quotes.iter().find(|quote| quote.id == *id).map_or_else(
        || id.as_str().to_owned(),
        |quote| quote.symbol.to_uppercase(),
    )
}
