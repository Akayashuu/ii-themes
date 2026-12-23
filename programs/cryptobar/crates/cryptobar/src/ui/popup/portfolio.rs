use std::rc::Rc;

use gtk4::prelude::*;
use gtk4::{Align, Box as GtkBox, Orientation, Overlay};

use super::donut::donut;
use super::model::Ctx;
use super::widgets::{
    amount, card, clear, dot, expanding, percent_chip, symbol_text, text, trend_class, wide_row,
};
use crate::portfolio::{self, Portfolio, Position};
use crate::render::format::{PriceFormat, quantity};

impl Ctx {
    pub(super) fn draw_portfolio(self: &Rc<Self>, format: PriceFormat) {
        clear(&self.widgets.wallet);
        let model = self.model.borrow();
        let portfolio = portfolio::compute(&model.quotes, &model.onchain);

        let card = card(14);
        card.append(&title(portfolio.as_ref()));
        card.append(&hero(
            portfolio.as_ref(),
            model.app.config.wallets.len(),
            format,
        ));
        if let Some(portfolio) = &portfolio {
            card.append(&positions(&portfolio.positions, format));
        }
        card.append(&self.wallets_section(&model, format));
        self.widgets.wallet.append(&card);
    }
}

fn title(portfolio: Option<&Portfolio>) -> GtkBox {
    let title = GtkBox::new(Orientation::Horizontal, 8);
    title.append(&expanding(text("PORTFOLIO", "title")));
    let change = portfolio.and_then(|portfolio| portfolio.change_24h_pct);
    if change.is_some() {
        title.append(&percent_chip(change));
    }
    title
}

fn hero(portfolio: Option<&Portfolio>, watched: usize, format: PriceFormat) -> GtkBox {
    let positions = portfolio.map_or(&[][..], |portfolio| portfolio.positions.as_slice());
    let total = portfolio.map_or(0.0, |portfolio| portfolio.total);

    let texts = GtkBox::new(Orientation::Vertical, 2);
    texts.set_valign(Align::Center);
    texts.append(&text(&format.price(total), "total"));
    if let Some(gain) = portfolio.and_then(|portfolio| portfolio.change_24h) {
        texts.append(&text(&gain_caption(gain, format), trend_class(Some(gain))));
    }
    texts.append(&text(&count_caption(positions.len(), watched), "muted"));

    let hero = GtkBox::new(Orientation::Horizontal, 18);
    hero.append(&ring(positions));
    hero.append(&texts);
    hero
}

fn ring(positions: &[Position]) -> Overlay {
    let count = text(&positions.len().to_string(), "ring-count");
    count.set_halign(Align::Center);
    count.set_valign(Align::Center);
    let ring = Overlay::new();
    ring.set_child(Some(&donut(positions)));
    ring.add_overlay(&count);
    ring
}

fn gain_caption(gain: f64, format: PriceFormat) -> String {
    let sign = if gain >= 0.0 { "+" } else { "−" };
    format!("{sign}{} over 24 h", format.price(gain.abs()))
}

fn count_caption(positions: usize, watched: usize) -> String {
    match (positions, watched) {
        (0, 0) => "Add a public address to see its balance".to_owned(),
        (0, watched) => format!("{watched} watched address(es), no balance"),
        (positions, 0) => format!("{positions} position(s)"),
        (positions, watched) => format!("{positions} position(s) · {watched} watched address(es)"),
    }
}

fn positions(positions: &[Position], format: PriceFormat) -> GtkBox {
    let inset = GtkBox::new(Orientation::Vertical, 0);
    inset.add_css_class("inset");
    for position in positions {
        inset.append(&position_row(position, format));
    }
    inset
}

fn position_row(position: &Position, format: PriceFormat) -> GtkBox {
    let share = text(&format!("{:.1} %", position.share * 100.0), "chip");
    share.add_css_class("flat");
    share.set_width_chars(7);

    let row = wide_row();
    row.append(&dot(&position.symbol));
    row.append(&symbol_text(&position.symbol.to_uppercase()));
    row.append(&expanding(text(&quantity(position.quantity), "muted")));
    row.append(&amount(&format.price(position.value)));
    row.append(&share);
    row
}
