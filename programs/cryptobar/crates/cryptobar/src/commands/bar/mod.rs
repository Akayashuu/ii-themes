//! `bar` subcommand: emission of the Waybar module.

mod session;
mod watched;

use std::io::Write;
use std::thread;
use std::time::{Duration, Instant};

use super::{CommandError, print, warn, warn_each};
use crate::alerts;
use crate::app::App;
use crate::model::Quote;
use crate::onchain;
use crate::output::Output;
use crate::render::waybar::{self, Markup, Snapshot};
use crate::state::{LoadedState, State};

use session::Session;
use watched::Watched;

const POLL: Duration = Duration::from_millis(400);

/// Emits one JSON line on standard output, from the data at hand.
///
/// # Errors
/// Fails when the state cannot be read or the output cannot be written. A
/// network outage never fails the command as long as a cache exists, and a
/// missing cache is shown as a degraded module with the cause on stderr.
pub fn once<Out: Write, Err: Write>(
    app: &App,
    markup: Markup,
    output: &mut Output<Out, Err>,
) -> Result<(), CommandError> {
    let mut session = Session::default();
    let (mut quotes, stale) = market_quotes(app, &mut session, output)?;
    app.icons.attach(&mut quotes);
    let loaded = app.state();
    session.report_state(&loaded, output)?;
    let balances = app.watcher().cached(&app.config.wallets);
    let tick = Tick {
        quotes,
        stale,
        loaded,
        balances,
    };
    tick.print(app, markup, output)
}

/// Emits one JSON line per refresh, and as soon as the configuration or the
/// selection changes. Logos, balances and alerts are kept up to date.
///
/// # Errors
/// Same as [`once`].
pub fn watch<Out: Write, Err: Write>(
    mut app: App,
    markup: Markup,
    output: &mut Output<Out, Err>,
) -> Result<(), CommandError> {
    let mut config_watch = Watched::start(app.config_path().to_path_buf(), output)?;
    let mut state_watch = Watched::start(State::default_path()?, output)?;
    let mut session = Session::default();

    loop {
        live_tick(&app, &mut session, output)?.print(&app, markup, output)?;
        let refresh_in = Duration::from_secs(app.config.refresh_interval.max(1));
        match sleep_until_woken(refresh_in, &mut config_watch, &mut state_watch, output)? {
            Wake::ConfigChanged => match app.reload() {
                Ok(reloaded) => app = reloaded,
                Err(failure) => warn(output, &failure)?,
            },
            Wake::StateChanged => {
                if state_watch.is_present() {
                    session.state_rewritten();
                }
            }
            Wake::RefreshDue => {}
        }
    }
}

enum Wake {
    ConfigChanged,
    StateChanged,
    RefreshDue,
}

fn sleep_until_woken<Out: Write, Err: Write>(
    refresh_in: Duration,
    config: &mut Watched,
    state: &mut Watched,
    output: &mut Output<Out, Err>,
) -> Result<Wake, CommandError> {
    let started = Instant::now();
    loop {
        thread::sleep(POLL);
        if config.changed(output)? {
            return Ok(Wake::ConfigChanged);
        }
        if state.changed(output)? {
            return Ok(Wake::StateChanged);
        }
        if started.elapsed() >= refresh_in {
            return Ok(Wake::RefreshDue);
        }
    }
}

struct Tick {
    quotes: Vec<Quote>,
    stale: bool,
    loaded: LoadedState,
    balances: onchain::Refresh,
}

impl Tick {
    fn print<Out: Write, Err: Write>(
        &self,
        app: &App,
        markup: Markup,
        output: &mut Output<Out, Err>,
    ) -> Result<(), CommandError> {
        warn_each(output, &self.balances.failures)?;
        let snapshot = Snapshot {
            quotes: &self.quotes,
            active: app.index_of(&self.loaded.state),
            config: &app.config,
            stale: self.stale,
            onchain: &onchain::totals(&self.balances.balances),
        };
        print(output, waybar::render(&snapshot, markup).to_line()?)
    }
}

fn live_tick<Out: Write, Err: Write>(
    app: &App,
    session: &mut Session,
    output: &mut Output<Out, Err>,
) -> Result<Tick, CommandError> {
    let (mut quotes, stale) = market_quotes(app, session, output)?;
    warn_each(output, &app.icons.fetch_missing(&mut quotes))?;
    let mut loaded = app.state();
    dispatch_alerts(app, &quotes, &mut loaded, session, output)?;
    let newly_failing = session.report_state(&loaded, output)?;
    if newly_failing && !loaded.is_writable() && !app.config.alerts.is_empty() {
        output
            .warning(format_args!(
                "cryptobar: alerts are paused until the state file {} is readable",
                app.state_path().display()
            ))
            .map_err(CommandError::Write)?;
    }
    Ok(Tick {
        quotes,
        stale,
        loaded,
        balances: app.watcher().refresh(&app.config.wallets),
    })
}

fn market_quotes<Out: Write, Err: Write>(
    app: &App,
    session: &mut Session,
    output: &mut Output<Out, Err>,
) -> Result<(Vec<Quote>, bool), CommandError> {
    let quotes = match app
        .source
        .markets_cached(&app.config.coins, app.config.currency)
    {
        Ok(cached) => {
            session.source_recovered();
            (cached.value, cached.stale)
        }
        Err(failure) => {
            session.report_source(&failure, output)?;
            (Vec::new(), true)
        }
    };
    if let Some(notice) = app.source.take_notice() {
        session.report_source(&notice, output)?;
    }
    Ok(quotes)
}

fn dispatch_alerts<Out: Write, Err: Write>(
    app: &App,
    quotes: &[Quote],
    loaded: &mut LoadedState,
    session: &mut Session,
    output: &mut Output<Out, Err>,
) -> Result<(), CommandError> {
    if app.config.alerts.is_empty() || !loaded.is_writable() {
        return Ok(());
    }
    let remembered = session.fired(&loaded.state.fired);
    let triggers = alerts::evaluate(&app.config, quotes);
    let (fresh, current) = alerts::diff(&triggers, remembered);
    for trigger in &fresh {
        if let Err(failure) = alerts::notify(trigger) {
            warn(output, &failure)?;
        }
    }
    if current != *remembered {
        loaded.state.fired.clone_from(&current);
        *remembered = current;
        match app.save_state(&loaded.state) {
            Ok(()) => session.state_rewritten(),
            Err(failure) => loaded.notices.push(failure),
        }
    }
    Ok(())
}
