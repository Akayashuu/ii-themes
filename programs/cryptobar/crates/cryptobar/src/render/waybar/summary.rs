use super::ink::Ink;
use super::payload::{HoldingRow, PortfolioSummary};
use crate::portfolio::{Portfolio, Position};
use crate::render::format;

pub(super) fn summary(wallet: &Portfolio, ink: Ink) -> PortfolioSummary {
    PortfolioSummary {
        total: ink.price(wallet.total),
        change_24h: match wallet.change_24h {
            Some(gain) if gain >= 0.0 => format!("+{}", ink.price(gain)),
            Some(gain) => ink.price(gain),
            None => format::MISSING.to_owned(),
        },
        change_24h_pct: ink.percent(wallet.change_24h_pct),
        positive: wallet.change_24h.is_some_and(|gain| gain >= 0.0),
        positions: wallet
            .positions
            .iter()
            .map(|position| holding(position, ink))
            .collect(),
    }
}

fn holding(position: &Position, ink: Ink) -> HoldingRow {
    HoldingRow {
        symbol: ink.symbol(&position.symbol),
        quantity: ink.quantity(position.quantity),
        value: ink.price(position.value),
        share: (position.share * 1000.0).round() / 1000.0,
        color: position.color.clone(),
    }
}
