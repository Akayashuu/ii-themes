use super::ink::Ink;
use super::module::Snapshot;
use crate::alerts::Trigger;
use crate::model::Quote;
use crate::portfolio::Portfolio;

pub(super) fn tooltip(
    snapshot: &Snapshot<'_>,
    wallet: Option<&Portfolio>,
    triggers: &[Trigger],
    ink: Ink,
) -> String {
    let mut lines: Vec<String> = snapshot
        .quotes
        .iter()
        .enumerate()
        .map(|(index, quote)| quote_line(quote, index == snapshot.active, ink))
        .collect();
    let notes = wallet
        .map(|wallet| wallet_line(wallet, ink))
        .into_iter()
        .chain(triggers.iter().map(|trigger| alert_line(trigger, ink)))
        .chain(
            snapshot
                .stale
                .then(|| ink.italic("stale data: network unavailable")),
        );
    for note in notes {
        lines.push(String::new());
        lines.push(note);
    }
    lines.join("\n")
}

fn quote_line(quote: &Quote, active: bool, ink: Ink) -> String {
    format!(
        "{} {}  {}   1h {}  24h {}  7d {}",
        if active { "▸" } else { " " },
        ink.bold(&ink.symbol(&quote.symbol)),
        ink.price(quote.price),
        ink.percent(quote.change_1h),
        ink.percent(quote.change_24h),
        ink.percent(quote.change_7d),
    )
}

fn wallet_line(wallet: &Portfolio, ink: Ink) -> String {
    format!(
        "{}  {}   24h {}",
        ink.bold("Portfolio"),
        ink.price(wallet.total),
        ink.percent(wallet.change_24h_pct),
    )
}

fn alert_line(trigger: &Trigger, ink: Ink) -> String {
    format!("⚠ {}", ink.text(&trigger.title))
}
