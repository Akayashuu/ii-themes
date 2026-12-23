use std::cell::RefCell;
use std::collections::{BTreeMap, HashMap};
use std::sync::Arc;
use std::sync::mpsc::{SendError, Sender};

use gtk4::glib;
use gtk4::prelude::*;
use gtk4::{Box as GtkBox, Label, Orientation, SearchEntry};

use super::widgets::text;
use crate::app::App;
use crate::model::{CoinId, Currency, Quote, Range};
use crate::onchain::{Balance, Refresh};
use crate::source::icons::IconError;
use crate::source::{SearchHit, SourceError};

pub(super) enum Msg {
    Found {
        generation: u64,
        hits: Result<Vec<SearchHit>, SourceError>,
        icon_failures: Vec<IconError>,
    },
    Quotes {
        quotes: Vec<Quote>,
        stale: bool,
        icon_failures: Vec<IconError>,
    },
    QuotesUnavailable(SourceError),
    Series {
        key: SeriesKey,
        points: Result<Vec<f64>, SourceError>,
    },
    Balances(Refresh),
}

pub(super) fn send_unless_closed(tx: &Sender<Msg>, message: Msg) {
    match tx.send(message) {
        Ok(()) | Err(SendError(_)) => {}
    }
}

#[derive(Debug, Clone, PartialEq, Eq, Hash)]
pub(super) struct SeriesKey {
    pub(super) id: CoinId,
    pub(super) range: Range,
    pub(super) currency: Currency,
}

pub(super) struct Model {
    pub(super) app: Arc<App>,
    pub(super) quotes: Vec<Quote>,
    pub(super) stale: bool,
    pub(super) answered: bool,
    pub(super) hits: Vec<SearchHit>,
    pub(super) range: Range,
    pub(super) series: HashMap<SeriesKey, Vec<f64>>,
    pub(super) onchain: BTreeMap<CoinId, f64>,
    pub(super) balances: Vec<Balance>,
    pub(super) generation: u64,
}

impl Model {
    pub(super) fn new(app: Arc<App>, quotes: Vec<Quote>, stale: bool) -> Self {
        Self {
            app,
            quotes,
            stale,
            answered: false,
            hits: Vec::new(),
            range: Range::D7,
            series: HashMap::new(),
            onchain: BTreeMap::new(),
            balances: Vec::new(),
            generation: 0,
        }
    }

    pub(super) fn adopt(&mut self, app: Arc<App>) {
        if app.config.currency != self.app.config.currency {
            self.quotes.clear();
            self.answered = false;
        }
        self.app = app;
    }

    pub(super) fn points(&self, quote: &Quote) -> Vec<f64> {
        if self.range == Range::D7 {
            return quote.sparkline.clone();
        }
        let key = SeriesKey {
            id: quote.id.clone(),
            range: self.range,
            currency: self.app.config.currency,
        };
        self.series.get(&key).cloned().unwrap_or_default()
    }
}

#[derive(Clone)]
pub(super) struct Widgets {
    pub(super) search: SearchEntry,
    pub(super) results: GtkBox,
    pub(super) detail: GtkBox,
    pub(super) list: GtkBox,
    pub(super) wallet: GtkBox,
    pub(super) alerts: GtkBox,
    pub(super) status: Label,
}

impl Widgets {
    pub(super) fn new() -> Self {
        let search = SearchEntry::new();
        search.set_placeholder_text(Some("Search a cryptocurrency to watch…"));
        let results = GtkBox::new(Orientation::Vertical, 0);
        results.set_visible(false);
        Self {
            search,
            results,
            detail: GtkBox::new(Orientation::Vertical, 14),
            list: GtkBox::new(Orientation::Vertical, 0),
            wallet: GtkBox::new(Orientation::Vertical, 0),
            alerts: GtkBox::new(Orientation::Vertical, 0),
            status: text("", "muted"),
        }
    }
}

pub(super) struct Ctx {
    pub(super) model: RefCell<Model>,
    pub(super) palette: gtk4::CssProvider,
    pub(super) widgets: Widgets,
    pub(super) tx: Sender<Msg>,
    pub(super) debounce: RefCell<Option<glib::SourceId>>,
}

impl Ctx {
    pub(super) fn app(&self) -> Arc<App> {
        Arc::clone(&self.model.borrow().app)
    }
}
