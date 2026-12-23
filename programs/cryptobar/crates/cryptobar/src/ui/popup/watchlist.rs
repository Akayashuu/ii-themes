use std::io;
use std::rc::Rc;

use gtk4::pango::EllipsizeMode;
use gtk4::prelude::*;
use gtk4::{Align, Box as GtkBox, ListBox, ListBoxRow, Orientation, SelectionMode};

use super::chart::{Curve, sparkline};
use super::identity::identity_widget;
use super::model::Ctx;
use super::status::Notice;
use super::widgets::{amount, clear, expanding, percent_chip, remove_button, text};
use crate::commands::nav;
use crate::model::{CoinId, Quote};
use crate::output::Output;
use crate::render::format::PriceFormat;

const SPARK_WIDTH: i32 = 72;
const SPARK_HEIGHT: i32 = 26;

impl Ctx {
    pub(super) fn draw_watchlist(self: &Rc<Self>, active: usize, format: PriceFormat) {
        clear(&self.widgets.list);
        let model = self.model.borrow();
        let list = ListBox::new();
        list.set_selection_mode(SelectionMode::None);
        list.add_css_class("card");
        for (index, id) in model.app.config.coins.iter().enumerate() {
            let content = model
                .quotes
                .iter()
                .find(|quote| quote.id == *id)
                .map_or_else(|| pending_row(id), |quote| quote_row(quote, format));
            content.append(&self.stop_watching_button(id));

            let row = ListBoxRow::new();
            row.set_child(Some(&content));
            if index == active {
                row.add_css_class("active");
            }
            list.append(&row);
        }
        let ctx = Rc::clone(self);
        list.connect_row_activated(move |_, row| {
            if let Ok(index) = usize::try_from(row.index()) {
                ctx.display_coin(index);
            }
        });
        self.widgets.list.append(&list);
    }

    fn stop_watching_button(self: &Rc<Self>, id: &CoinId) -> gtk4::Button {
        let ctx = Rc::clone(self);
        let target = id.as_str().to_owned();
        remove_button("Stop watching", move || {
            let written = ctx.app().editor().remove_coin(&target);
            ctx.adopt(written, &format!("{target} removed"));
        })
    }

    fn display_coin(self: &Rc<Self>, index: usize) {
        let mut output = Output::new(io::sink(), io::stderr());
        match nav::select(&self.app(), &mut output, index) {
            Ok(()) => {
                self.clear_notice();
                self.redraw();
            }
            Err(failure) => self.show_notice(&Notice::failure(&failure)),
        }
    }
}

fn quote_row(quote: &Quote, format: PriceFormat) -> GtkBox {
    let curve = Curve::new(&quote.sparkline, quote.change_7d.unwrap_or(0.0));
    let spark = sparkline(curve, SPARK_WIDTH, SPARK_HEIGHT);
    spark.set_valign(Align::Center);
    let price = amount(&format.price(quote.price));
    price.set_hexpand(true);
    let change = percent_chip(quote.change_24h);
    change.set_width_chars(8);

    let row = GtkBox::new(Orientation::Horizontal, 10);
    row.append(&identity_widget(quote, 32));
    row.append(&names(quote));
    row.append(&spark);
    row.append(&price);
    row.append(&change);
    row
}

fn names(quote: &Quote) -> GtkBox {
    let name = text(&quote.name, "muted");
    name.set_ellipsize(EllipsizeMode::End);
    let names = GtkBox::new(Orientation::Vertical, 0);
    names.set_valign(Align::Center);
    names.set_size_request(96, -1);
    names.append(&text(&quote.symbol.to_uppercase(), "rowsym"));
    names.append(&name);
    names
}

fn pending_row(id: &CoinId) -> GtkBox {
    let row = GtkBox::new(Orientation::Horizontal, 10);
    row.append(&expanding(text(id.as_str(), "muted")));
    row.append(&text("loading…", "muted"));
    row
}
