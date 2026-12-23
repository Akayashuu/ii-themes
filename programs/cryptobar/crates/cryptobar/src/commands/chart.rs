//! `chart` subcommand: braille chart in the terminal.

use std::env;
use std::io::Write;
use std::process::Command;

use super::{CommandError, load_state, print_text, warn};
use crate::app::App;
use crate::config::Config;
use crate::model::{CoinId, Range, Series};
use crate::output::{Output, column_width, push_line};
use crate::render::braille;
use crate::render::format::{PriceFormat, percent};

const AXIS_WIDTH: usize = 12;
const MIN_COLS: usize = 20;
const MIN_ROWS: usize = 4;
const MAX_ROWS: usize = 24;
const DEFAULT_COLS: usize = 80;
const DEFAULT_ROWS: usize = 24;

/// Prints the chart of `coin` over the requested range.
///
/// # Errors
/// Fails when the id is invalid, when no cryptocurrency is configured, or when
/// the series is unavailable and missing from the cache.
pub fn run<Out: Write, Err: Write>(
    app: &App,
    coin: Option<&str>,
    range: Range,
    output: &mut Output<Out, Err>,
) -> Result<(), CommandError> {
    let id = match coin {
        Some(raw) => CoinId::parse(raw)?,
        None => app
            .config
            .coins
            .get(app.index_of(&load_state(app, output)?.state))
            .or_else(|| app.config.coins.first())
            .cloned()
            .ok_or(CommandError::NoCoin)?,
    };

    let cached = app
        .source
        .series_cached(&id, range, app.config.currency)
        .map_err(|source| CommandError::Series {
            id: id.as_str().to_owned(),
            source,
        })?;
    if let Some(notice) = app.source.take_notice() {
        warn(output, &notice)?;
    }

    let (cols, rows) = viewport();
    print_text(
        output,
        render(&cached.value, &app.config, cols, rows, cached.stale),
    )
}

fn viewport() -> (usize, usize) {
    terminal_size::terminal_size().map_or((DEFAULT_COLS, DEFAULT_ROWS), |(columns, rows)| {
        (usize::from(columns.0), usize::from(rows.0))
    })
}

/// Composes the header, the plot and the axis. Pure function: fully testable.
#[must_use]
pub fn render(series: &Series, config: &Config, cols: usize, rows: usize, stale: bool) -> String {
    let format = config.price_format();
    let mut out = String::new();
    push_line(&mut out, header(series, format));
    if stale {
        push_line(&mut out, "stale data, network unavailable");
    }
    out.push('\n');
    push_plot(&mut out, &series.points, format, cols, rows);
    out
}

fn header(series: &Series, format: PriceFormat) -> String {
    let last = series.points.last().copied().unwrap_or(0.0);
    let first = series.points.first().copied().unwrap_or(last);
    let change = (first.abs() > f64::EPSILON).then(|| (last - first) / first * 100.0);
    format!(
        "{}  {}   {}  ({})",
        series.id.as_str().to_uppercase(),
        format.price(last),
        percent(change),
        series.range.slug(),
    )
}

fn push_plot(out: &mut String, points: &[f64], format: PriceFormat, cols: usize, rows: usize) {
    let plot_cols = cols.saturating_sub(AXIS_WIDTH).max(MIN_COLS);
    let plot_rows = rows.saturating_sub(4).clamp(MIN_ROWS, MAX_ROWS);
    let lines = braille::plot(points, plot_cols, plot_rows);
    let (min, max) = braille::bounds(points);
    let (highest, lowest) = (format.price(max), format.price(min));
    let width = column_width([highest.as_str(), lowest.as_str()]);
    let last_row = lines.len().saturating_sub(1);
    for (row, line) in lines.iter().enumerate() {
        let label = if row == 0 {
            highest.as_str()
        } else if row == last_row {
            lowest.as_str()
        } else {
            ""
        };
        push_line(out, format_args!("{label:>width$} │{line}"));
    }
}

/// Opens the chart in a new terminal window.
///
/// # Errors
/// Fails when no terminal is configured, the executable path is unknown, or the
/// configured emulator cannot be started.
pub fn spawn_terminal(app: &App, coin: Option<&str>, range: Range) -> Result<(), CommandError> {
    let terminal = app.config.terminal.trim();
    if terminal.is_empty() {
        return Err(CommandError::NoTerminal);
    }
    let exe = env::current_exe().map_err(CommandError::Executable)?;
    let mut command = Command::new(terminal);
    command
        .arg("-e")
        .arg(exe)
        .arg("chart")
        .arg("--range")
        .arg(range.slug());
    if let Some(coin) = coin {
        command.arg(coin);
    }
    command.spawn().map_err(|source| CommandError::Launch {
        program: terminal.to_owned(),
        source,
    })?;
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    fn config() -> Config {
        Config::parse("coins = [\"bitcoin\"]").unwrap()
    }

    fn series(points: Vec<f64>) -> Series {
        Series {
            id: CoinId::parse("bitcoin").unwrap(),
            range: Range::D7,
            points,
        }
    }

    #[test]
    fn the_header_holds_the_symbol_the_price_and_the_range() {
        let out = render(&series(vec![100.0, 110.0]), &config(), 80, 20, false);
        let header = out.lines().next().unwrap();
        assert!(header.contains("BITCOIN"));
        assert!(header.contains("7d"), "header: {header}");
    }

    #[test]
    fn the_change_is_computed_between_the_first_and_last_point() {
        let out = render(&series(vec![100.0, 110.0]), &config(), 80, 20, false);
        assert!(out.lines().next().unwrap().contains("10.0"));
    }

    #[test]
    fn the_stale_state_is_reported() {
        let out = render(&series(vec![1.0, 2.0]), &config(), 80, 20, true);
        assert!(out.contains("stale"));
    }

    #[test]
    fn the_axis_carries_the_max_on_top_and_the_min_at_the_bottom() {
        let out = render(&series(vec![10.0, 50.0]), &config(), 80, 20, false);
        let plot: Vec<&str> = out.lines().filter(|line| line.contains('│')).collect();
        assert!(plot.first().unwrap().contains("50"));
        assert!(plot.last().unwrap().contains("10"));
    }

    #[test]
    fn a_tiny_terminal_yields_no_zero_dimension() {
        let out = render(&series(vec![1.0, 2.0, 3.0]), &config(), 1, 1, false);
        assert!(out.contains('│'));
    }

    #[test]
    fn an_empty_series_does_not_panic() {
        let out = render(&series(Vec::new()), &config(), 80, 20, false);
        assert_ne!(out.len(), 0);
    }

    #[test]
    fn a_series_starting_at_zero_announces_no_change() {
        let out = render(&series(vec![0.0, 5.0]), &config(), 80, 20, false);
        assert!(out.lines().next().unwrap().contains('—'));
    }
}
