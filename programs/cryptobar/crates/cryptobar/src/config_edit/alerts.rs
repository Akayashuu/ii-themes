use toml_edit::{Item, Table, Value};

use super::editor::Editor;
use super::error::EditError;
use super::tables;
use crate::config::{Alert, Config};

const ALERTS: &str = "alerts";

impl Editor {
    /// Adds an alert.
    ///
    /// # Errors
    /// See [`Self::apply`]: an alert on an unwatched cryptocurrency or without
    /// any condition makes the configuration invalid.
    pub fn add_alert(&self, alert: &Alert) -> Result<Config, EditError> {
        let mut table = Table::new();
        table.insert("coin", Item::Value(Value::from(alert.coin.as_str())));
        for (field, threshold) in [
            ("above", alert.above),
            ("below", alert.below),
            ("change_pct", alert.change_pct),
        ] {
            if let Some(threshold) = threshold {
                table.insert(field, Item::Value(Value::from(threshold)));
            }
        }
        if !alert.enabled {
            table.insert("enabled", Item::Value(Value::from(false)));
        }
        self.apply(|document| tables::push(document, ALERTS, table))
    }

    /// Removes the alert at the given index.
    ///
    /// # Errors
    /// Fails when the index is out of the list, or for the reasons of
    /// [`Self::apply`].
    pub fn remove_alert(&self, index: usize) -> Result<Config, EditError> {
        self.apply(|document| tables::remove(document, ALERTS, index))
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::config_edit::fixtures::{editor, seed};
    use crate::model::CoinId;
    use std::fs;

    fn alert(coin: &str, above: Option<f64>) -> Alert {
        Alert {
            coin: CoinId::parse(coin).unwrap(),
            above,
            below: None,
            change_pct: None,
            enabled: true,
        }
    }

    #[test]
    fn an_alert_is_added_then_removed() {
        let (_guard, editor) = editor();
        seed(&editor, "coins = [\"bitcoin\"]\n");
        let config = editor.add_alert(&alert("bitcoin", Some(100.0))).unwrap();
        assert_eq!(config.alerts.len(), 1);
        assert_eq!(config.alerts.first().unwrap().above, Some(100.0));
        let after_removal = editor.remove_alert(0).unwrap();
        assert_eq!(after_removal.alerts.len(), 0);
    }

    #[test]
    fn an_alert_without_a_condition_is_rejected() {
        let (_guard, editor) = editor();
        seed(&editor, "coins = [\"bitcoin\"]\n");
        editor.add_alert(&alert("bitcoin", None)).unwrap_err();
    }

    #[test]
    fn an_alert_on_an_unwatched_coin_leaves_the_file_untouched() {
        let (_guard, editor) = editor();
        let original = "coins = [\"bitcoin\"]\n";
        seed(&editor, original);
        editor.add_alert(&alert("solana", Some(1.0))).unwrap_err();
        assert_eq!(fs::read_to_string(editor.path()).unwrap(), original);
    }
}
