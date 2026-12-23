use std::cell::RefCell;
use std::rc::Rc;
use std::sync::Arc;
use std::sync::mpsc::channel;

use gtk4::gdk::{Display, Key};
use gtk4::glib;
use gtk4::prelude::*;
use gtk4::{Align, Application, ApplicationWindow, Box as GtkBox, Orientation};

use super::error::PopupError;
use super::model::{Ctx, Model, Msg, Widgets};
use super::search::wire_search;
use super::status::Notice;
use super::style::CSS;
use super::widgets::{expanding, pill, text};
use super::worker::drain;
use crate::app::App;
use crate::commands::nav;
use crate::model::Quote;

const APP_ID: &str = "dev.akayashuu.cryptobar";
const MARGIN: i32 = 18;
const PALETTE_PRIORITY: u32 = gtk4::STYLE_PROVIDER_PRIORITY_USER.saturating_add(1);

/// Opens the window and returns when it closes.
///
/// # Errors
/// Fails when GTK exits without success, typically outside a graphical session.
pub fn show(app: App, quotes: Vec<Quote>, stale: bool) -> Result<(), PopupError> {
    let gtk_app = Application::builder().application_id(APP_ID).build();
    gtk_app.connect_startup(|_| {
        let sheet = gtk4::CssProvider::new();
        sheet.load_from_data(CSS);
        install(&sheet, gtk4::STYLE_PROVIDER_PRIORITY_USER);
    });

    let seed = RefCell::new(Some(Model::new(Arc::new(app), quotes, stale)));
    gtk_app.connect_activate(move |gtk_app| {
        let first_activation = seed.borrow_mut().take();
        if let Some(model) = first_activation {
            open(gtk_app, model);
        } else if let Some(window) = gtk_app.windows().first() {
            toggle(window);
        }
    });

    let no_arguments: [&str; 0] = [];
    if gtk_app.run_with_args(&no_arguments) == glib::ExitCode::SUCCESS {
        Ok(())
    } else {
        Err(PopupError::Exited)
    }
}

fn install(sheet: &gtk4::CssProvider, priority: u32) {
    if let Some(display) = Display::default() {
        gtk4::style_context_add_provider_for_display(&display, sheet, priority);
    }
}

fn toggle(window: &gtk4::Window) {
    if window.is_active() {
        window.close();
    } else {
        window.present();
    }
}

fn open(gtk_app: &Application, model: Model) {
    let (tx, rx) = channel::<Msg>();
    let ctx = Rc::new(Ctx {
        model: RefCell::new(model),
        palette: gtk4::CssProvider::new(),
        widgets: Widgets::new(),
        tx,
        debounce: RefCell::new(None),
    });
    install(&ctx.palette, PALETTE_PRIORITY);
    wire_search(&ctx);
    drain(Rc::clone(&ctx), rx);

    let window = ApplicationWindow::builder()
        .application(gtk_app)
        .title("cryptobar")
        .default_width(620)
        .default_height(920)
        .resizable(true)
        .child(&content(&ctx))
        .build();
    close_on_escape(&window);

    ctx.redraw();
    ctx.reload();
    window.present();
    ctx.widgets.search.grab_focus();
}

fn close_on_escape(window: &ApplicationWindow) {
    let keys = gtk4::EventControllerKey::new();
    let owner = window.downgrade();
    keys.connect_key_pressed(move |_, key, _, _| {
        if key != Key::Escape {
            return glib::Propagation::Proceed;
        }
        if let Some(open) = owner.upgrade() {
            open.close();
        }
        glib::Propagation::Stop
    });
    window.add_controller(keys);
}

fn content(ctx: &Rc<Ctx>) -> GtkBox {
    let pages = pages(ctx);
    let tabs = gtk4::StackSwitcher::new();
    tabs.set_stack(Some(&pages));
    tabs.set_halign(Align::Fill);
    tabs.add_css_class("tabs");

    let content = GtkBox::new(Orientation::Vertical, 14);
    content.set_margin_top(MARGIN);
    content.set_margin_bottom(MARGIN);
    content.set_margin_start(MARGIN);
    content.set_margin_end(MARGIN);
    content.append(&title_bar(ctx));
    content.append(&ctx.widgets.search);
    content.append(&ctx.widgets.results);
    content.append(&tabs);
    content.append(&pages);
    content.append(&ctx.widgets.status);
    content
}

fn pages(ctx: &Rc<Ctx>) -> gtk4::Stack {
    let widgets = &ctx.widgets;
    let pages = gtk4::Stack::new();
    pages.set_transition_type(gtk4::StackTransitionType::Crossfade);
    pages.set_vexpand(true);
    for (name, title, sections) in [
        ("prices", "Prices", &[&widgets.detail, &widgets.list][..]),
        ("portfolio", "Portfolio", &[&widgets.wallet]),
        ("alerts", "Alerts", &[&widgets.alerts]),
        ("settings", "Settings", &[&ctx.settings_card()]),
    ] {
        pages.add_titled(&page(sections), Some(name), title);
    }
    pages
}

fn page(sections: &[&GtkBox]) -> gtk4::ScrolledWindow {
    let column = GtkBox::new(Orientation::Vertical, 14);
    for section in sections {
        column.append(*section);
    }
    let scroller = gtk4::ScrolledWindow::new();
    scroller.set_hscrollbar_policy(gtk4::PolicyType::Never);
    scroller.set_child(Some(&column));
    scroller.set_vexpand(true);
    scroller
}

fn title_bar(ctx: &Rc<Ctx>) -> GtkBox {
    let bar = GtkBox::new(Orientation::Horizontal, 8);
    bar.append(&expanding(text("CRYPTOBAR", "title")));
    let owner = Rc::clone(ctx);
    bar.append(&pill("Refresh", move || owner.refresh()));
    bar
}

impl Ctx {
    fn refresh(&self) {
        if let Err(failure) = nav::refresh(&self.app()) {
            self.show_notice(&Notice::failure(&failure));
            return;
        }
        self.model.borrow_mut().series.clear();
        self.inform("Refreshing…");
        self.reload();
    }
}
