use std::iter;
use std::rc::Rc;

use gtk4::glib;
use gtk4::pango::EllipsizeMode;
use gtk4::prelude::*;
use gtk4::{Align, Box as GtkBox, Label, Orientation, SpinButton, Widget};

use super::model::Ctx;
use super::widgets::{card, dropdown, picked, select, text};
use crate::config::MIN_REFRESH_INTERVAL;
use crate::config_edit::Setting;
use crate::model::{Currency, Decimals};
use crate::numeric::to_f64;

const MOST_DECIMALS: u8 = 8;

struct Control {
    name: &'static str,
    hint: &'static str,
    widget: Widget,
}

impl Control {
    fn new(name: &'static str, hint: &'static str, widget: impl IsA<Widget>) -> Self {
        Self {
            name,
            hint,
            widget: widget.upcast(),
        }
    }

    fn row(&self) -> GtkBox {
        let name = Label::new(Some(self.name));
        name.set_xalign(0.0);
        let hint = text(self.hint, "muted");
        hint.set_wrap(true);
        let texts = GtkBox::new(Orientation::Vertical, 0);
        texts.set_hexpand(true);
        texts.set_valign(Align::Center);
        texts.append(&name);
        texts.append(&hint);

        self.widget.set_halign(Align::End);
        self.widget.set_valign(Align::Center);
        let row = GtkBox::new(Orientation::Horizontal, 10);
        row.set_margin_top(4);
        row.set_margin_bottom(4);
        row.append(&texts);
        row.append(&self.widget);
        row
    }
}

struct Spin {
    min: f64,
    max: f64,
    step: f64,
    value: f64,
}

impl Spin {
    fn button(&self) -> SpinButton {
        let button = SpinButton::with_range(self.min, self.max, self.step);
        button.set_value(self.value);
        button.set_numeric(true);
        button.set_width_chars(5);
        button
    }
}

impl Ctx {
    pub(super) fn settings_card(self: &Rc<Self>) -> GtkBox {
        let card = card(10);
        for (heading, controls) in [
            ("QUOTES", self.quote_controls()),
            ("DISPLAY", self.display_controls()),
            ("SYSTEM", self.system_controls()),
        ] {
            let title = text(heading, "title");
            title.set_margin_top(4);
            card.append(&title);
            let group = GtkBox::new(Orientation::Vertical, 2);
            group.add_css_class("inset");
            for control in controls {
                group.append(&control.row());
            }
            card.append(&group);
        }
        card.append(&self.config_path_text());
        card
    }

    fn quote_controls(self: &Rc<Self>) -> Vec<Control> {
        let app = self.app();
        vec![
            Control::new(
                "Currency",
                "Currency the prices are displayed in",
                self.currency_picker(),
            ),
            Control::new(
                "Refresh",
                "Interval between two readings, in seconds",
                self.spin(
                    &Spin {
                        min: to_f64(MIN_REFRESH_INTERVAL),
                        max: 3600.0,
                        step: 5.0,
                        value: to_f64(app.config.refresh_interval),
                    },
                    Setting::RefreshInterval,
                    "Interval saved",
                ),
            ),
            Control::new(
                "Automatic rotation",
                "Seconds between two coins; 0 for the scroll wheel alone",
                self.spin(
                    &Spin {
                        min: 0.0,
                        max: 3600.0,
                        step: 5.0,
                        value: to_f64(app.config.cycle_interval),
                    },
                    Setting::CycleInterval,
                    "Rotation saved",
                ),
            ),
        ]
    }

    fn display_controls(self: &Rc<Self>) -> Vec<Control> {
        vec![
            Control::new(
                "Decimals",
                "\"auto\" adapts to the order of magnitude of the price",
                self.decimals_picker(),
            ),
            Control::new(
                "Curve in the bar",
                "Sparkline next to the price",
                self.sparkline_switch(),
            ),
            Control::new(
                "Curve width",
                "Number of characters of the sparkline",
                self.spin(
                    &Spin {
                        min: 1.0,
                        max: 64.0,
                        step: 1.0,
                        value: to_f64(self.app().config.sparkline_width),
                    },
                    Setting::SparklineWidth,
                    "Width saved",
                ),
            ),
        ]
    }

    fn system_controls(self: &Rc<Self>) -> Vec<Control> {
        vec![
            Control::new(
                "Waybar signal",
                "SIGRTMIN+n used to wake the bar up",
                self.spin(
                    &Spin {
                        min: 1.0,
                        max: 30.0,
                        step: 1.0,
                        value: f64::from(self.app().config.waybar_signal),
                    },
                    Setting::WaybarSignal,
                    "Signal saved",
                ),
            ),
            Control::new(
                "Terminal",
                "Opened by the right click; confirm with Enter",
                self.terminal_entry(),
            ),
        ]
    }

    fn currency_picker(self: &Rc<Self>) -> gtk4::DropDown {
        let captions: Vec<String> = Currency::ALL
            .iter()
            .map(|currency| format!("{} {}", currency.as_str().to_uppercase(), currency.symbol()))
            .collect();
        let picker = dropdown(&captions);
        select(&picker, Currency::ALL, &self.app().config.currency);
        let ctx = Rc::clone(self);
        picker.connect_selected_notify(move |picker| {
            if let Some(currency) = picked(picker, Currency::ALL).copied() {
                let caption = currency.as_str().to_uppercase();
                ctx.save(Setting::Currency(currency), &format!("Currency: {caption}"));
            }
        });
        picker
    }

    fn decimals_picker(self: &Rc<Self>) -> gtk4::DropDown {
        let options: Vec<Decimals> = iter::once(Decimals::Auto)
            .chain((0..=MOST_DECIMALS).map(Decimals::Fixed))
            .collect();
        let captions: Vec<String> = options.iter().map(Decimals::to_string).collect();
        let picker = dropdown(&captions);
        select(&picker, &options, &self.app().config.decimals);
        let ctx = Rc::clone(self);
        picker.connect_selected_notify(move |picker| {
            if let Some(decimals) = picked(picker, &options).copied() {
                ctx.save(Setting::Decimals(decimals), "Decimals saved");
            }
        });
        picker
    }

    fn sparkline_switch(self: &Rc<Self>) -> gtk4::Switch {
        let switch = gtk4::Switch::new();
        switch.set_active(self.app().config.sparkline);
        let ctx = Rc::clone(self);
        switch.connect_state_set(move |_, active| {
            ctx.save(Setting::Sparkline(active), "Sparkline saved");
            glib::Propagation::Proceed
        });
        switch
    }

    fn terminal_entry(self: &Rc<Self>) -> gtk4::Entry {
        let entry = gtk4::Entry::new();
        entry.set_text(&self.app().config.terminal);
        entry.set_width_chars(14);
        let ctx = Rc::clone(self);
        entry.connect_activate(move |entry| {
            let terminal = entry.text().trim().to_owned();
            if terminal.is_empty() {
                ctx.warn("The terminal cannot be empty");
            } else {
                ctx.save(Setting::Terminal(terminal), "Terminal saved");
            }
        });
        entry
    }

    fn spin(
        self: &Rc<Self>,
        spin: &Spin,
        setting: fn(u32) -> Setting,
        saved: &'static str,
    ) -> SpinButton {
        let button = spin.button();
        let ctx = Rc::clone(self);
        button.connect_value_changed(move |button| {
            if let Ok(value) = u32::try_from(button.value_as_int()) {
                ctx.save(setting(value), saved);
            }
        });
        button
    }

    fn save(self: &Rc<Self>, setting: Setting, saved: &str) {
        let written = self.app().editor().set(setting);
        self.adopt(written, saved);
    }

    fn config_path_text(&self) -> Label {
        let path = text(&self.app().config_path().display().to_string(), "muted");
        path.set_selectable(true);
        path.set_ellipsize(EllipsizeMode::Middle);
        path
    }
}
