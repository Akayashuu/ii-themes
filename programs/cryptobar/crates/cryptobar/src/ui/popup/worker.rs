use std::error::Error;
use std::rc::Rc;
use std::sync::mpsc::{Receiver, TryRecvError};
use std::thread;
use std::time::Duration;

use gtk4::glib;

use super::model::{Ctx, Msg, SeriesKey, send_unless_closed};
use super::status::Notice;
use crate::app::App;
use crate::model::{Quote, Range};
use crate::onchain::{self, Refresh};
use crate::source::{SearchHit, SourceError};

const DRAIN: Duration = Duration::from_millis(120);

impl Ctx {
    pub(super) fn reload(&self) {
        self.in_background(read_quotes);
        self.in_background(|app| Msg::Balances(app.watcher().refresh(&app.config.wallets)));
    }

    pub(super) fn request_series(&self, quote: &Quote, range: Range) {
        if range == Range::D7 {
            return;
        }
        let key = SeriesKey {
            id: quote.id.clone(),
            range,
            currency: self.app().config.currency,
        };
        if self.model.borrow().series.contains_key(&key) {
            return;
        }
        self.in_background(move |app| Msg::Series {
            points: app
                .source
                .series_cached(&key.id, key.range, key.currency)
                .map(|cached| cached.value.points),
            key,
        });
    }

    pub(super) fn in_background(&self, read: impl FnOnce(&App) -> Msg + Send + 'static) {
        let app = self.app();
        let tx = self.tx.clone();
        thread::spawn(move || send_unless_closed(&tx, read(&app)));
    }

    fn receive(self: &Rc<Self>, message: Msg) {
        match message {
            Msg::Quotes {
                quotes,
                stale,
                icon_failures,
            } => {
                self.receive_quotes(quotes, stale);
                self.report_first(&icon_failures);
            }
            Msg::QuotesUnavailable(failure) => self.lose_quotes(&failure),
            Msg::Balances(refresh) => self.receive_balances(refresh),
            Msg::Series { key, points } => self.receive_series(key, points),
            Msg::Found {
                generation,
                hits,
                icon_failures,
            } => {
                if self.model.borrow().generation == generation {
                    self.receive_hits(hits);
                    self.report_first(&icon_failures);
                }
            }
        }
    }

    fn receive_quotes(self: &Rc<Self>, quotes: Vec<Quote>, stale: bool) {
        {
            let mut model = self.model.borrow_mut();
            model.quotes = quotes;
            model.stale = stale;
            model.answered = true;
        };
        self.redraw();
    }

    fn lose_quotes(self: &Rc<Self>, failure: &SourceError) {
        {
            let mut model = self.model.borrow_mut();
            model.stale = true;
            model.answered = true;
        };
        self.redraw();
        self.show_notice(&Notice::failure(failure));
    }

    fn receive_balances(self: &Rc<Self>, refresh: Refresh) {
        {
            let mut model = self.model.borrow_mut();
            model.onchain = onchain::totals(&refresh.balances);
            model.balances = refresh.balances;
        };
        self.redraw();
        self.report_first(&refresh.failures);
    }

    fn receive_series(self: &Rc<Self>, key: SeriesKey, points: Result<Vec<f64>, SourceError>) {
        match points {
            Ok(points) => {
                self.model.borrow_mut().series.insert(key, points);
                self.redraw();
            }
            Err(failure) => self.show_notice(&Notice::failure(&failure)),
        }
    }

    fn receive_hits(self: &Rc<Self>, hits: Result<Vec<SearchHit>, SourceError>) {
        let hits = match hits {
            Ok(hits) => {
                self.inform(if hits.is_empty() { "No result" } else { "" });
                hits
            }
            Err(failure) => {
                self.show_notice(&Notice::failure(&failure));
                Vec::new()
            }
        };
        self.model.borrow_mut().hits = hits;
        self.draw_results();
    }

    fn report_first<E: Error>(&self, failures: &[E]) {
        if let Some(failure) = failures.first() {
            self.show_notice(&Notice::failure(failure));
        }
    }
}

fn read_quotes(app: &App) -> Msg {
    match app
        .source
        .markets_cached(&app.config.coins, app.config.currency)
    {
        Ok(cached) => {
            let mut quotes = cached.value;
            let icon_failures = app.icons.fetch_missing(&mut quotes);
            Msg::Quotes {
                quotes,
                stale: cached.stale,
                icon_failures,
            }
        }
        Err(failure) => Msg::QuotesUnavailable(failure),
    }
}

pub(super) fn drain(ctx: Rc<Ctx>, rx: Receiver<Msg>) {
    glib::timeout_add_local(DRAIN, move || {
        loop {
            match rx.try_recv() {
                Ok(message) => ctx.receive(message),
                Err(TryRecvError::Empty) => return glib::ControlFlow::Continue,
                Err(TryRecvError::Disconnected) => return glib::ControlFlow::Break,
            }
        }
    });
}
