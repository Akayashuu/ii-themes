use std::cell::Cell;
use std::rc::Rc;

use gtk4::prelude::*;
use gtk4::{Align, Box as GtkBox, Label, Orientation};

use super::chart::{Curve, Hover, chart};
use super::export::Export;
use super::hover::attach_hover;
use super::model::Ctx;
use super::status::Notice;
use super::widgets::{card, expanding, pill, text};
use crate::model::{Quote, Range};
use crate::render::braille;
use crate::render::format::PriceFormat;

fn caption(range: Range) -> &'static str {
    match range {
        Range::H1 => "Last hour",
        Range::H24 => "Last 24 hours",
        Range::D7 => "Last 7 days",
        Range::D30 => "Last 30 days",
        Range::Y1 => "Last 12 months",
    }
}

impl Ctx {
    pub(super) fn chart_card(
        self: &Rc<Self>,
        quote: &Quote,
        points: &[f64],
        range: Range,
        format: PriceFormat,
    ) -> GtkBox {
        let change = match (points.first(), points.last()) {
            (Some(first), Some(last)) => last - first,
            _ => quote.change_7d.unwrap_or(0.0),
        };
        let curve = Curve::new(points, change);
        let hover: Hover = Rc::new(Cell::new(None));
        let area = chart(curve.clone(), Rc::clone(&hover));
        let readout = text(" ", "muted");
        attach_hover(&area, &readout, &hover, &curve.samples, range, format);

        let card = card(10);
        card.append(&self.range_pills(range));
        card.append(&area);
        card.append(&readout);
        card.append(&self.chart_footer(quote, curve, range, format));
        card
    }

    fn range_pills(self: &Rc<Self>, active: Range) -> GtkBox {
        let pills = GtkBox::new(Orientation::Horizontal, 4);
        pills.set_halign(Align::Start);
        for range in Range::ALL.iter().copied() {
            let ctx = Rc::clone(self);
            let choice = pill(range.slug(), move || ctx.set_range(range));
            if range == active {
                choice.add_css_class("on");
            }
            pills.append(&choice);
        }
        pills
    }

    fn chart_footer(
        self: &Rc<Self>,
        quote: &Quote,
        curve: Curve,
        range: Range,
        format: PriceFormat,
    ) -> GtkBox {
        let footer = GtkBox::new(Orientation::Horizontal, 8);
        footer.append(&expanding(text(caption(range), "muted")));
        footer.append(&extent(&curve, format));
        let export = Rc::new(Export {
            curve,
            symbol: quote.symbol.to_uppercase(),
            range,
        });
        self.append_export_button(&footer, "PNG", "Export the curve as an image", {
            let export = Rc::clone(&export);
            move || export.png()
        });
        self.append_export_button(
            &footer,
            "CSV",
            "Export the points as a spreadsheet",
            move || export.csv(),
        );
        footer
    }

    fn append_export_button(
        self: &Rc<Self>,
        footer: &GtkBox,
        caption: &str,
        tooltip: &str,
        export: impl Fn() -> super::export::Exported + 'static,
    ) {
        let ctx = Rc::clone(self);
        let button = pill(caption, move || match export() {
            Ok(path) => ctx.inform(&format!("exported to {}", path.display())),
            Err(failure) => ctx.show_notice(&Notice::failure(&failure)),
        });
        button.set_tooltip_text(Some(tooltip));
        footer.append(&button);
    }
}

fn extent(curve: &Curve, format: PriceFormat) -> Label {
    if !curve.is_drawable() {
        return text("loading…", "muted");
    }
    let (low, high) = braille::bounds(&curve.samples);
    text(
        &format!("{} to {}", format.price(low), format.price(high)),
        "muted",
    )
}
