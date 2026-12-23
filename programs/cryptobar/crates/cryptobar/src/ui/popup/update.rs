use std::rc::Rc;
use std::sync::Arc;

use gtk4::prelude::*;

use super::header::header;
use super::identity::badge_css;
use super::market::market_card;
use super::model::{Ctx, Model};
use super::status::{Notice, compose};
use super::widgets::{clear, text};
use crate::config::Config;
use crate::config_edit::EditError;
use crate::model::{Quote, Range};
use crate::render::format::PriceFormat;

struct Displayed {
    quote: Option<Quote>,
    points: Vec<f64>,
    range: Range,
    stale: bool,
    answered: bool,
}

impl Displayed {
    fn of(model: &Model, active: usize) -> Self {
        let quote = model
            .app
            .config
            .coins
            .get(active)
            .and_then(|id| model.quotes.iter().find(|quote| quote.id == *id));
        Self {
            points: quote.map_or_else(Vec::new, |quote| model.points(quote)),
            quote: quote.cloned(),
            range: model.range,
            stale: model.stale && !model.quotes.is_empty(),
            answered: model.answered,
        }
    }
}

impl Ctx {
    pub(super) fn adopt(self: &Rc<Self>, written: Result<Config, EditError>, message: &str) {
        if let Err(failure) = written {
            self.show_notice(&Notice::failure(&failure));
            return;
        }
        let reloaded = self.app().reload();
        match reloaded {
            Ok(app) => {
                let signalled = app.notify();
                self.model.borrow_mut().adopt(Arc::new(app));
                self.reload();
                let mut notices = vec![Notice::info(message)];
                if let Err(failure) = signalled {
                    notices.push(Notice::failure(&failure));
                }
                self.redraw_with(notices);
            }
            Err(failure) => self.show_notice(&Notice::failure(&failure)),
        }
    }

    pub(super) fn set_range(self: &Rc<Self>, range: Range) {
        if self.model.borrow().range == range {
            return;
        }
        self.model.borrow_mut().range = range;
        self.redraw();
    }

    pub(super) fn redraw(self: &Rc<Self>) {
        self.redraw_with(Vec::new());
    }

    fn redraw_with(self: &Rc<Self>, mut notices: Vec<Notice>) {
        let app = self.app();
        let loaded = app.state();
        let active = app.index_of(&loaded.state);
        let format = app.config.price_format();
        notices.extend(loaded.notices.iter().map(Notice::of_state));
        if let Some(notice) = compose(&notices) {
            self.show_notice(&notice);
        }
        self.palette
            .load_from_data(&badge_css(&self.model.borrow().quotes));

        let displayed = Displayed::of(&self.model.borrow(), active);
        self.draw_detail(&displayed, format);
        self.draw_watchlist(active, format);
        self.draw_portfolio(format);
        self.draw_alerts(format);
        self.draw_results();
    }

    fn draw_detail(self: &Rc<Self>, displayed: &Displayed, format: PriceFormat) {
        let detail = &self.widgets.detail;
        clear(detail);
        if let Some(quote) = &displayed.quote {
            detail.append(&header(quote, format));
            detail.append(&self.chart_card(quote, &displayed.points, displayed.range, format));
            if let Some(market) = market_card(quote, format) {
                detail.append(&market);
            }
            self.request_series(quote, displayed.range);
        } else if displayed.answered {
            detail.append(&text("No data: check the network connection", "muted"));
        } else {
            detail.append(&text("Loading prices…", "muted"));
        }
        if displayed.stale {
            detail.append(&text("Cached data, network unavailable", "muted"));
        }
    }
}
