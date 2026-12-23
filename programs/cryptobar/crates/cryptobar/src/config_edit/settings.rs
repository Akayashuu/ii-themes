use toml_edit::{Item, Value};

use super::editor::Editor;
use super::error::EditError;
use crate::config::Config;
use crate::model::{Currency, Decimals};

/// A top-level setting of the configuration, with the value to write.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Setting {
    /// Quote currency of every price.
    Currency(Currency),
    /// Decimals of the displayed prices.
    Decimals(Decimals),
    /// Seconds between two network refreshes.
    RefreshInterval(u32),
    /// Seconds between two automatic rotations, `0` for manual only.
    CycleInterval(u32),
    /// Whether the bar draws a sparkline.
    Sparkline(bool),
    /// Width of the sparkline, in cells.
    SparklineWidth(u32),
    /// Terminal emulator opened by a right click.
    Terminal(String),
    /// Real-time signal number that refreshes Waybar.
    WaybarSignal(u32),
}

impl Setting {
    fn key(&self) -> &'static str {
        match self {
            Self::Currency(_) => "currency",
            Self::Decimals(_) => "decimals",
            Self::RefreshInterval(_) => "refresh_interval",
            Self::CycleInterval(_) => "cycle_interval",
            Self::Sparkline(_) => "sparkline",
            Self::SparklineWidth(_) => "sparkline_width",
            Self::Terminal(_) => "terminal",
            Self::WaybarSignal(_) => "waybar_signal",
        }
    }

    fn into_value(self) -> Value {
        match self {
            Self::Currency(currency) => currency.as_str().into(),
            Self::Decimals(Decimals::Auto) => "auto".into(),
            Self::Decimals(Decimals::Fixed(places)) => i64::from(places).into(),
            Self::RefreshInterval(number)
            | Self::CycleInterval(number)
            | Self::SparklineWidth(number)
            | Self::WaybarSignal(number) => i64::from(number).into(),
            Self::Sparkline(shown) => shown.into(),
            Self::Terminal(command) => command.into(),
        }
    }
}

impl Editor {
    /// Writes a setting, keeping the comment that follows it.
    ///
    /// # Errors
    /// See [`Self::apply`].
    pub fn set(&self, setting: Setting) -> Result<Config, EditError> {
        self.apply(|document| {
            let key = setting.key();
            let mut value = setting.into_value();
            match document.get(key).and_then(Item::as_value) {
                Some(written) => value.decor_mut().clone_from(written.decor()),
                None => value.decor_mut().set_prefix(" "),
            }
            document.insert(key, Item::Value(value));
            Ok(())
        })
    }
}

#[cfg(test)]
mod tests {
    use std::fs;

    use super::*;
    use crate::config_edit::fixtures::{editor, seed};

    #[test]
    fn replacing_a_value_keeps_the_line_comment() {
        let (_guard, editor) = editor();
        seed(
            &editor,
            "coins = [\"bitcoin\"]\nrefresh_interval = 60 # every minute\n",
        );
        let config = editor.set(Setting::RefreshInterval(120)).unwrap();
        assert_eq!(config.refresh_interval, 120);
        let raw = fs::read_to_string(editor.path()).unwrap();
        assert!(raw.contains("# every minute"), "lost decor: {raw}");
    }

    #[test]
    fn an_invalid_value_leaves_the_file_untouched() {
        let (_guard, editor) = editor();
        let original = "coins = [\"bitcoin\"]\nrefresh_interval = 60\n";
        seed(&editor, original);
        editor.set(Setting::RefreshInterval(1)).unwrap_err();
        assert_eq!(fs::read_to_string(editor.path()).unwrap(), original);
    }

    #[test]
    fn every_setting_reaches_the_field_it_names() {
        let (_guard, editor) = editor();
        seed(&editor, "coins = [\"bitcoin\"]\n");
        for setting in [
            Setting::Currency(Currency::Usd),
            Setting::Decimals(Decimals::Fixed(3)),
            Setting::RefreshInterval(90),
            Setting::CycleInterval(7),
            Setting::Sparkline(false),
            Setting::SparklineWidth(12),
            Setting::Terminal("foot".to_owned()),
            Setting::WaybarSignal(9),
        ] {
            editor.set(setting).unwrap();
        }
        let config = Config::load_from(editor.path()).unwrap();
        assert_eq!(config.currency, Currency::Usd);
        assert_eq!(config.decimals, Decimals::Fixed(3));
        assert_eq!(config.refresh_interval, 90);
        assert_eq!(config.cycle_interval, 7);
        assert!(!config.sparkline);
        assert_eq!(config.sparkline_width, 12);
        assert_eq!(config.terminal, "foot");
        assert_eq!(config.waybar_signal, 9);
        let restored = editor.set(Setting::Decimals(Decimals::Auto)).unwrap();
        assert_eq!(restored.decimals, Decimals::Auto);
    }
}
