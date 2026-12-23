use std::rc::Rc;
use std::time::Duration;

use gtk4::glib;
use gtk4::pango::EllipsizeMode;
use gtk4::prelude::*;
use gtk4::{Box as GtkBox, Label, ListBox, ListBoxRow, Orientation, SelectionMode};

use super::identity::identity_of;
use super::model::{Ctx, Msg};
use super::widgets::{add_button, clear, expanding, text};
use crate::app::App;
use crate::model::CoinId;
use crate::source::SearchHit;

const SEARCH_DEBOUNCE: Duration = Duration::from_millis(350);
const SEARCH_MIN_LEN: usize = 2;
const SEARCH_LIMIT: usize = 8;

impl Ctx {
    pub(super) fn draw_results(self: &Rc<Self>) {
        clear(&self.widgets.results);
        let model = self.model.borrow();
        self.widgets.results.set_visible(!model.hits.is_empty());
        if model.hits.is_empty() {
            return;
        }
        let list = ListBox::new();
        list.set_selection_mode(SelectionMode::None);
        list.add_css_class("card");
        for hit in &model.hits {
            let content = hit_row(hit);
            if model.app.config.coins.contains(&hit.id) {
                content.append(&text("watched", "muted"));
            } else {
                let ctx = Rc::clone(self);
                let id = hit.id.clone();
                content.append(&add_button("Add", move || ctx.add_coin(&id)));
            }
            let row = ListBoxRow::new();
            row.set_child(Some(&content));
            row.set_activatable(false);
            list.append(&row);
        }
        self.widgets.results.append(&list);
    }

    fn add_coin(self: &Rc<Self>, id: &CoinId) {
        let written = self.app().editor().add_coin(id);
        if written.is_ok() {
            self.widgets.search.set_text("");
            self.model.borrow_mut().hits.clear();
        }
        self.adopt(written, &format!("{id} added"));
    }

    fn search(&self, term: String) {
        let generation = {
            let mut model = self.model.borrow_mut();
            model.generation = model.generation.saturating_add(1);
            model.generation
        };
        self.in_background(move |app| find(app, &term, generation));
    }

    fn search_soon(self: &Rc<Self>, term: String) {
        let ctx = Rc::clone(self);
        let pending = glib::timeout_add_local_once(SEARCH_DEBOUNCE, move || {
            ctx.debounce.borrow_mut().take();
            ctx.search(term);
        });
        *self.debounce.borrow_mut() = Some(pending);
    }

    fn forget_search(self: &Rc<Self>) {
        {
            let mut model = self.model.borrow_mut();
            model.generation = model.generation.saturating_add(1);
            model.hits.clear();
        };
        self.clear_notice();
        self.draw_results();
    }
}

fn find(app: &App, term: &str, generation: u64) -> Msg {
    let mut icon_failures = Vec::new();
    let hits = app.source.search(term).map(|mut hits| {
        hits.truncate(SEARCH_LIMIT);
        for hit in &mut hits {
            match app.icons.ensure(hit.id.as_str(), hit.image.as_deref()) {
                Ok(icon) => hit.icon = icon,
                Err(failure) => icon_failures.push(failure),
            }
        }
        hits
    });
    Msg::Found {
        generation,
        hits,
        icon_failures,
    }
}

fn hit_row(hit: &SearchHit) -> GtkBox {
    let symbol = text(&hit.symbol.to_uppercase(), "rowsym");
    symbol.set_width_chars(8);
    let name = Label::new(Some(&hit.name));
    name.set_xalign(0.0);
    name.set_ellipsize(EllipsizeMode::End);

    let row = GtkBox::new(Orientation::Horizontal, 10);
    row.append(&identity_of(hit.icon.as_deref(), &hit.symbol, 22));
    row.append(&symbol);
    row.append(&expanding(name));
    row
}

pub(super) fn wire_search(ctx: &Rc<Ctx>) {
    let owner = Rc::clone(ctx);
    ctx.widgets.search.connect_search_changed(move |entry| {
        if let Some(pending) = owner.debounce.borrow_mut().take() {
            pending.remove();
        }
        let term = entry.text().trim().to_owned();
        if term.chars().count() < SEARCH_MIN_LEN {
            owner.forget_search();
        } else {
            owner.search_soon(term);
        }
    });
}
