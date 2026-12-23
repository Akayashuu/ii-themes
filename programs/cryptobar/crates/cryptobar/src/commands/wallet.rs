//! `portfolio` subcommand: valuation in the terminal.

use std::io::Write;

use super::{CommandError, print_text, warn, warn_each};
use crate::app::App;
use crate::config::Config;
use crate::onchain;
use crate::output::{Output, column_width, push_line};
use crate::portfolio::{self, Portfolio, Position};
use crate::render::format::{self, PriceFormat};

/// Prints the portfolio valued at the last known prices.
///
/// # Errors
/// Fails when stdout cannot be written or stderr cannot receive a warning. A
/// network outage or an unreachable chain is reported on stderr and in the
/// output, the cache stays useful.
pub fn run<Out: Write, Err: Write>(
    app: &App,
    output: &mut Output<Out, Err>,
) -> Result<(), CommandError> {
    let (mut quotes, stale) = match app
        .source
        .markets_cached(&app.config.coins, app.config.currency)
    {
        Ok(cached) => (cached.value, cached.stale),
        Err(failure) => {
            warn(output, &failure)?;
            (Vec::new(), true)
        }
    };
    app.icons.attach(&mut quotes);
    let refresh = app.watcher().refresh(&app.config.wallets);
    warn_each(output, &refresh.failures)?;
    let onchain = onchain::totals(&refresh.balances);
    let wallet = portfolio::compute(&quotes, &onchain);
    print_text(output, render(wallet.as_ref(), &app.config, stale))
}

/// Formats the portfolio. Pure function: testable without network.
#[must_use]
pub fn render(wallet: Option<&Portfolio>, config: &Config, stale: bool) -> String {
    let Some(wallet) = wallet else {
        return "No watched address. Add a PUBLIC ADDRESS to the configuration, \
                never a private key, never a recovery phrase:\n\n    \
                [[wallets]]\n    chain = \"bitcoin\"\n    address = \"bc1q…\"\n"
            .to_owned();
    };
    let format = config.price_format();
    let mut out = table(wallet, format);
    if let Some(gain) = wallet.change_24h {
        let sign = if gain >= 0.0 { "+" } else { "" };
        push_line(
            &mut out,
            format_args!(
                "24 h  {sign}{}  ({})",
                format.price(gain),
                format::percent(wallet.change_24h_pct)
            ),
        );
    }
    if stale {
        push_line(&mut out, "\nstale data, network unavailable");
    }
    out
}

struct Row {
    symbol: String,
    quantity: String,
    value: String,
    share: String,
}

impl Row {
    fn new(position: &Position, format: PriceFormat) -> Self {
        Self {
            symbol: position.symbol.to_uppercase(),
            quantity: format::quantity(position.quantity),
            value: format.price(position.value),
            share: format!("{:.1} %", position.share * 100.0),
        }
    }
}

fn table(wallet: &Portfolio, format: PriceFormat) -> String {
    const TOTAL: &str = "TOTAL";
    let rows: Vec<Row> = wallet
        .positions
        .iter()
        .map(|position| Row::new(position, format))
        .collect();
    let total = format.price(wallet.total);
    let symbols = column_width(rows.iter().map(|row| row.symbol.as_str()).chain([TOTAL]));
    let quantities = column_width(rows.iter().map(|row| row.quantity.as_str()));
    let values = column_width(
        rows.iter()
            .map(|row| row.value.as_str())
            .chain([total.as_str()]),
    );
    let shares = column_width(rows.iter().map(|row| row.share.as_str()));

    let mut out = String::new();
    for Row {
        symbol,
        quantity,
        value,
        share,
    } in &rows
    {
        push_line(
            &mut out,
            format_args!(
                "{symbol:<symbols$}  {quantity:>quantities$}  {value:>values$}  {share:>shares$}"
            ),
        );
    }
    push_line(
        &mut out,
        format_args!(
            "\n{TOTAL:<symbols$}  {empty:>quantities$}  {total:>values$}",
            empty = ""
        ),
    );
    out
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::model::{CoinId, Quote, fixtures};
    use std::collections::BTreeMap;

    fn quote(id: &str, symbol: &str, price: f64, change_24h: Option<f64>) -> Quote {
        Quote {
            symbol: symbol.to_owned(),
            name: symbol.to_owned(),
            price,
            change_24h,
            ..fixtures::quote(id)
        }
    }

    fn held(quantity: f64) -> BTreeMap<CoinId, f64> {
        BTreeMap::from([(CoinId::parse("bitcoin").unwrap(), quantity)])
    }

    #[test]
    fn without_an_address_the_message_says_what_to_do() {
        let config = Config::parse("coins = [\"bitcoin\"]").unwrap();
        let out = render(None, &config, false);
        assert!(out.contains("[[wallets]]"), "unclear message: {out}");
    }

    #[test]
    fn the_table_shows_rows_total_and_change() {
        let config = Config::parse("coins = [\"bitcoin\"]").unwrap();
        let quotes = [quote("bitcoin", "BTC", 110.0, Some(10.0))];
        let wallet = portfolio::compute(&quotes, &held(2.0)).unwrap();
        let out = render(Some(&wallet), &config, false);
        assert!(out.contains("BTC"));
        assert!(out.contains("TOTAL"));
        assert!(out.contains("24 h"));
        assert!(out.contains("100.0 %"), "missing share: {out}");
    }

    #[test]
    fn the_total_lines_up_with_the_values() {
        let config = Config::parse("coins = [\"bitcoin\"]").unwrap();
        let quotes = [quote("bitcoin", "BTC", 110.0, None)];
        let wallet = portfolio::compute(&quotes, &held(2.0)).unwrap();
        let out = render(Some(&wallet), &config, false);
        let ends: Vec<_> = out.lines().filter_map(|line| line.find('€')).collect();
        assert_eq!(ends.len(), 2, "two amounts expected: {out}");
        assert_eq!(ends.first(), ends.get(1), "misaligned: {out}");
    }

    #[test]
    fn the_stale_cache_is_reported() {
        let config = Config::parse("coins = [\"bitcoin\"]").unwrap();
        let quotes = [quote("bitcoin", "BTC", 1.0, None)];
        let wallet = portfolio::compute(&quotes, &held(1.0)).unwrap();
        assert!(render(Some(&wallet), &config, true).contains("stale"));
    }
}
