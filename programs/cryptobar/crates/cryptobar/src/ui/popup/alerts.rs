use std::rc::Rc;

use gtk4::prelude::*;
use gtk4::{Box as GtkBox, DropDown, Entry, Orientation};

use super::error::PopupError;
use super::model::Ctx;
use super::number::typed_number;
use super::status::Notice;
use super::widgets::{
    add_button, card, clear, dropdown, entry, expanding, picked, remove_button, symbol_of,
    symbol_text, text, wide_row,
};
use crate::config::Alert;
use crate::model::{CoinId, Quote};
use crate::render::format::PriceFormat;

struct AlertForm {
    ids: Vec<CoinId>,
    coin: DropDown,
    above: Entry,
    below: Entry,
    change: Entry,
}

impl AlertForm {
    fn new(ids: &[CoinId], quotes: &[Quote]) -> Self {
        let symbols: Vec<String> = ids.iter().map(|id| symbol_of(id, quotes)).collect();
        Self {
            ids: ids.to_vec(),
            coin: dropdown(&symbols),
            above: entry("above", 10),
            below: entry("below", 10),
            change: entry("± %", 6),
        }
    }

    fn alert(&self) -> Result<Option<Alert>, PopupError> {
        let Some(coin) = picked(&self.coin, &self.ids) else {
            return Ok(None);
        };
        Ok(Some(Alert {
            coin: coin.clone(),
            above: typed_number(&self.above)?,
            below: typed_number(&self.below)?,
            change_pct: typed_number(&self.change)?,
            enabled: true,
        }))
    }

    fn row(&self) -> GtkBox {
        let row = GtkBox::new(Orientation::Horizontal, 8);
        row.append(&self.coin);
        row.append(&self.above);
        row.append(&self.below);
        row.append(&self.change);
        row
    }
}

impl Ctx {
    pub(super) fn draw_alerts(self: &Rc<Self>, format: PriceFormat) {
        clear(&self.widgets.alerts);
        let model = self.model.borrow();
        let config = &model.app.config;

        let card = card(10);
        card.append(&text("ALERTS", "title"));
        if config.alerts.is_empty() {
            card.append(&text(
                "No alert. Watch mode (`bar --watch`) notifies as soon as a threshold is crossed.",
                "muted",
            ));
        }
        for (index, alert) in config.alerts.iter().enumerate() {
            card.append(&self.alert_row(index, alert, &model.quotes, format));
        }
        if !config.coins.is_empty() {
            card.append(&self.alert_form(AlertForm::new(&config.coins, &model.quotes)));
        }
        self.widgets.alerts.append(&card);
    }

    fn alert_row(
        self: &Rc<Self>,
        index: usize,
        alert: &Alert,
        quotes: &[Quote],
        format: PriceFormat,
    ) -> GtkBox {
        let row = wide_row();
        row.append(&symbol_text(&symbol_of(&alert.coin, quotes)));
        row.append(&expanding(text(&alert_caption(alert, format), "muted")));
        let ctx = Rc::clone(self);
        row.append(&remove_button("Delete the alert", move || {
            let written = ctx.app().editor().remove_alert(index);
            ctx.adopt(written, "alert deleted");
        }));
        row
    }

    fn alert_form(self: &Rc<Self>, form: AlertForm) -> GtkBox {
        let row = form.row();
        let ctx = Rc::clone(self);
        row.append(&add_button("Add", move || match form.alert() {
            Ok(Some(alert)) => {
                let written = ctx.app().editor().add_alert(&alert);
                ctx.adopt(written, "alert added");
            }
            Ok(None) => {}
            Err(failure) => ctx.show_notice(&Notice::failure(&failure)),
        }));
        row
    }
}

fn alert_caption(alert: &Alert, format: PriceFormat) -> String {
    let conditions: Vec<String> = [
        alert
            .above
            .map(|above| format!("above {}", format.price(above))),
        alert
            .below
            .map(|below| format!("below {}", format.price(below))),
        alert
            .change_pct
            .map(|change| format!("24 h change ≥ {change} %")),
    ]
    .into_iter()
    .flatten()
    .collect();
    let caption = conditions.join(" · ");
    if alert.enabled {
        caption
    } else {
        format!("{caption}  (disabled)")
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::model::{Currency, Decimals};

    #[test]
    fn the_alert_caption_describes_every_condition() {
        let alert = Alert {
            coin: CoinId::parse("bitcoin").unwrap(),
            above: Some(100_000.0),
            below: None,
            change_pct: Some(5.0),
            enabled: false,
        };
        let format = PriceFormat {
            currency: Currency::Usd,
            decimals: Decimals::Auto,
        };
        let above = format.price(100_000.0);
        assert_eq!(
            alert_caption(&alert, format),
            format!("above {above} · 24 h change ≥ 5 %  (disabled)")
        );
    }
}
