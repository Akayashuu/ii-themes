//! Price threshold evaluation.
//!
//! The module is deliberately pure: it turns a configuration and a batch of
//! quotes into triggers. The notification itself is a side effect isolated in
//! [`notify`], and the memory of what already fired lives in the runtime state.
//! That separation makes the anti-repeat rule testable without a network or a
//! notification daemon.
//!
//! Re-arming rule: an alert stays "fired" as long as its condition holds, and
//! re-arms as soon as it becomes false again. A price oscillating around the
//! threshold therefore only notifies on crossings, and a price that stays above
//! only notifies once.

use std::collections::BTreeSet;
use std::io::{self, ErrorKind};
use std::process::{Command, Stdio};

use crate::config::{Alert, Config};
use crate::model::Quote;
use crate::render::format::{PriceFormat, percent};

/// A crossed condition, in a form comparable from one tick to the next.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Kind {
    /// The price reached the `above` ceiling of the alert.
    Above,
    /// The price fell under the `below` floor of the alert.
    Below,
    /// The 24 h change reached the absolute `change_pct` of the alert.
    Change,
}

impl Kind {
    /// Stable lowercase name of the condition, used in the memorised key.
    #[must_use]
    pub fn slug(self) -> &'static str {
        match self {
            Self::Above => "above",
            Self::Below => "below",
            Self::Change => "change",
        }
    }

    fn urgency(self) -> &'static str {
        match self {
            Self::Above | Self::Below => "critical",
            Self::Change => "normal",
        }
    }
}

/// A condition that holds right now.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Trigger {
    /// Stable identity of the condition, independent of the current price: it
    /// is what gets memorised so the same thing is not notified twice.
    pub key: String,
    /// Ticker symbol of the watched cryptocurrency.
    pub symbol: String,
    /// Condition that was crossed.
    pub kind: Kind,
    /// Notification title, short and readable in a corner of the screen.
    pub title: String,
    /// Notification body, with the price and the threshold.
    pub body: String,
}

/// Every condition that holds for this batch of quotes.
///
/// Disabled alerts, and those whose coin has no quote, are ignored: a network
/// outage must neither notify nor re-arm anything.
#[must_use]
pub fn evaluate(config: &Config, quotes: &[Quote]) -> Vec<Trigger> {
    let format = config.price_format();
    config
        .alerts
        .iter()
        .filter(|alert| alert.enabled)
        .filter_map(|alert| {
            let quote = quotes.iter().find(|quote| quote.id == alert.coin)?;
            Some([
                ceiling_crossed(alert, quote, format),
                floor_crossed(alert, quote, format),
                moved_enough(alert, quote, format),
            ])
        })
        .flatten()
        .flatten()
        .collect()
}

fn ceiling_crossed(alert: &Alert, quote: &Quote, format: PriceFormat) -> Option<Trigger> {
    let ceiling = alert.above.filter(|ceiling| quote.price >= *ceiling)?;
    Some(Trigger {
        key: memory_key(quote, Kind::Above, ceiling),
        symbol: quote.symbol.clone(),
        kind: Kind::Above,
        title: format!("{} above {}", quote.symbol, format.price(ceiling)),
        body: format!("{} is at {}.", quote.name, format.price(quote.price)),
    })
}

fn floor_crossed(alert: &Alert, quote: &Quote, format: PriceFormat) -> Option<Trigger> {
    let floor = alert.below.filter(|floor| quote.price <= *floor)?;
    Some(Trigger {
        key: memory_key(quote, Kind::Below, floor),
        symbol: quote.symbol.clone(),
        kind: Kind::Below,
        title: format!("{} below {}", quote.symbol, format.price(floor)),
        body: format!("{} is at {}.", quote.name, format.price(quote.price)),
    })
}

fn moved_enough(alert: &Alert, quote: &Quote, format: PriceFormat) -> Option<Trigger> {
    let amplitude = alert.change_pct?;
    let change = quote
        .change_24h
        .filter(|change| change.is_finite() && change.abs() >= amplitude)?;
    Some(Trigger {
        key: memory_key(quote, Kind::Change, amplitude),
        symbol: quote.symbol.clone(),
        kind: Kind::Change,
        title: format!("{} moved by {}", quote.symbol, percent(Some(change))),
        body: format!(
            "{} is at {} after 24 h.",
            quote.name,
            format.price(quote.price)
        ),
    })
}

fn memory_key(quote: &Quote, kind: Kind, threshold: f64) -> String {
    format!("{}:{}:{threshold}", quote.id, kind.slug())
}

/// Splits the holding conditions into "new" and "already known", and returns
/// the set to memorise for the next tick.
#[must_use]
pub fn diff(triggers: &[Trigger], fired: &BTreeSet<String>) -> (Vec<Trigger>, BTreeSet<String>) {
    let current: BTreeSet<String> = triggers.iter().map(|trigger| trigger.key.clone()).collect();
    let fresh = triggers
        .iter()
        .filter(|trigger| !fired.contains(&trigger.key))
        .cloned()
        .collect();
    (fresh, current)
}

/// Failures to run `notify-send`.
#[derive(Debug, thiserror::Error)]
pub enum AlertError {
    /// `notify-send` could not be started.
    #[error("could not run notify-send")]
    Spawn(#[source] io::Error),
    /// `notify-send` could not be waited for.
    #[error("could not wait for notify-send")]
    Wait(#[source] io::Error),
}

/// Sends a desktop notification.
///
/// A missing `notify-send` binary or notification daemon is not a failure: the
/// bar keeps showing the alert, only the bubble is missing. The exit status of
/// `notify-send` is not read for the same reason.
///
/// # Errors
/// Fails when `notify-send` exists but cannot be started or waited for.
pub fn notify(trigger: &Trigger) -> Result<(), AlertError> {
    let spawned = Command::new("notify-send")
        .arg("--app-name=cryptobar")
        .arg("--icon=network-transmit-receive")
        .arg(format!("--urgency={}", trigger.kind.urgency()))
        .arg(format!(
            "--hint=string:x-canonical-private-synchronous:cryptobar-{}",
            trigger.key
        ))
        .arg(&trigger.title)
        .arg(&trigger.body)
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .spawn();
    match spawned {
        Ok(mut child) => child.wait().map(drop).map_err(AlertError::Wait),
        Err(absent) if absent.kind() == ErrorKind::NotFound => Ok(()),
        Err(failure) => Err(AlertError::Spawn(failure)),
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::model::fixtures;

    fn quote(id: &str, symbol: &str, price: f64, change_24h: Option<f64>) -> Quote {
        Quote {
            symbol: symbol.to_owned(),
            name: symbol.to_owned(),
            price,
            change_24h,
            ..fixtures::quote(id)
        }
    }

    fn cfg(alerts: &str) -> Config {
        Config::parse(&format!("coins = [\"bitcoin\"]\n{alerts}")).unwrap()
    }

    #[test]
    fn a_crossed_ceiling_fires() {
        let config = cfg("[[alerts]]\ncoin = \"bitcoin\"\nabove = 100000\n");
        let triggers = evaluate(&config, &[quote("bitcoin", "BTC", 101_000.0, None)]);
        assert_eq!(triggers.len(), 1);
        assert_eq!(triggers.first().unwrap().kind, Kind::Above);
    }

    #[test]
    fn an_unreached_ceiling_does_not_fire() {
        let config = cfg("[[alerts]]\ncoin = \"bitcoin\"\nabove = 100000\n");
        assert_eq!(
            evaluate(&config, &[quote("bitcoin", "BTC", 99_000.0, None)]).len(),
            0
        );
    }

    #[test]
    fn a_crossed_floor_fires() {
        let config = cfg("[[alerts]]\ncoin = \"bitcoin\"\nbelow = 50000\n");
        let triggers = evaluate(&config, &[quote("bitcoin", "BTC", 49_000.0, None)]);
        assert_eq!(triggers.first().unwrap().kind, Kind::Below);
    }

    #[test]
    fn the_amplitude_counts_both_ways() {
        let config = cfg("[[alerts]]\ncoin = \"bitcoin\"\nchange_pct = 5\n");
        assert_eq!(
            evaluate(&config, &[quote("bitcoin", "BTC", 1.0, Some(-6.0))]).len(),
            1
        );
        assert_eq!(
            evaluate(&config, &[quote("bitcoin", "BTC", 1.0, Some(6.0))]).len(),
            1
        );
        assert_eq!(
            evaluate(&config, &[quote("bitcoin", "BTC", 1.0, Some(2.0))]).len(),
            0
        );
    }

    #[test]
    fn a_missing_change_does_not_fire() {
        let config = cfg("[[alerts]]\ncoin = \"bitcoin\"\nchange_pct = 5\n");
        assert_eq!(
            evaluate(&config, &[quote("bitcoin", "BTC", 1.0, None)]).len(),
            0
        );
        assert_eq!(
            evaluate(&config, &[quote("bitcoin", "BTC", 1.0, Some(f64::NAN))]).len(),
            0
        );
    }

    #[test]
    fn a_disabled_alert_is_ignored() {
        let config = cfg("[[alerts]]\ncoin = \"bitcoin\"\nabove = 1\nenabled = false\n");
        assert_eq!(
            evaluate(&config, &[quote("bitcoin", "BTC", 100.0, None)]).len(),
            0
        );
    }

    #[test]
    fn without_a_quote_nothing_fires_or_re_arms() {
        let config = cfg("[[alerts]]\ncoin = \"bitcoin\"\nabove = 1\n");
        assert_eq!(evaluate(&config, &[]).len(), 0);
    }

    #[test]
    fn an_already_fired_condition_does_not_notify_again() {
        let config = cfg("[[alerts]]\ncoin = \"bitcoin\"\nabove = 100000\n");
        let triggers = evaluate(&config, &[quote("bitcoin", "BTC", 101_000.0, None)]);
        let (fresh, fired) = diff(&triggers, &BTreeSet::new());
        assert_eq!(fresh.len(), 1);
        let (again, still) = diff(&triggers, &fired);
        assert_eq!(again.len(), 0);
        assert_eq!(still, fired);
    }

    #[test]
    fn a_condition_that_falls_back_re_arms() {
        let config = cfg("[[alerts]]\ncoin = \"bitcoin\"\nabove = 100000\n");
        let (_, fired) = diff(
            &evaluate(&config, &[quote("bitcoin", "BTC", 101_000.0, None)]),
            &BTreeSet::new(),
        );
        let (_, cleared) = diff(
            &evaluate(&config, &[quote("bitcoin", "BTC", 90_000.0, None)]),
            &fired,
        );
        assert_eq!(cleared.len(), 0);
        let (fresh, _) = diff(
            &evaluate(&config, &[quote("bitcoin", "BTC", 101_000.0, None)]),
            &cleared,
        );
        assert_eq!(fresh.len(), 1);
    }

    #[test]
    fn changing_the_threshold_re_arms_the_alert() {
        let config = cfg("[[alerts]]\ncoin = \"bitcoin\"\nabove = 100000\n");
        let (_, fired) = diff(
            &evaluate(&config, &[quote("bitcoin", "BTC", 101_000.0, None)]),
            &BTreeSet::new(),
        );
        let raised_config = cfg("[[alerts]]\ncoin = \"bitcoin\"\nabove = 100500\n");
        let (fresh, _) = diff(
            &evaluate(&raised_config, &[quote("bitcoin", "BTC", 101_000.0, None)]),
            &fired,
        );
        assert_eq!(fresh.len(), 1);
    }

    #[test]
    fn one_block_can_combine_several_conditions() {
        let config = cfg("[[alerts]]\ncoin = \"bitcoin\"\nabove = 100000\nchange_pct = 5\n");
        let triggers = evaluate(&config, &[quote("bitcoin", "BTC", 101_000.0, Some(9.0))]);
        assert_eq!(triggers.len(), 2);
    }
}
