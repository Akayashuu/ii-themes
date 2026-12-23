//! HTTP client shared by every network access: one identity, no redirect, a
//! bounded wait and a bounded response.

use std::env;
use std::time::Duration;

use ureq::Body;
use ureq::http::Response;

const USER_AGENT: &str = concat!(
    "cryptobar/",
    env!("CARGO_PKG_VERSION"),
    " (+https://github.com/Akayashuu/ii-themes/tree/main/programs/cryptobar)"
);

/// How long a request may take.
#[derive(Debug, Clone, Copy)]
pub(crate) struct Patience {
    pub(crate) connect: Duration,
    pub(crate) total: Duration,
}

impl Patience {
    /// For the figures the program exists to show.
    pub(crate) const ESSENTIAL: Self = Self {
        connect: Duration::from_secs(5),
        total: Duration::from_secs(10),
    };
    /// For the decoration the display does without.
    pub(crate) const DECORATIVE: Self = Self {
        connect: Duration::from_secs(3),
        total: Duration::from_secs(6),
    };
}

pub(crate) fn agent(patience: Patience) -> ureq::Agent {
    ureq::Agent::config_builder()
        .timeout_connect(Some(patience.connect))
        .timeout_global(Some(patience.total))
        .user_agent(USER_AGENT)
        .max_redirects(0)
        .build()
        .into()
}

pub(crate) fn text(mut response: Response<Body>, limit: u64) -> Result<String, ureq::Error> {
    response
        .body_mut()
        .with_config()
        .limit(limit)
        .read_to_string()
}

pub(crate) fn bytes(mut response: Response<Body>, limit: u64) -> Result<Vec<u8>, ureq::Error> {
    response.body_mut().with_config().limit(limit).read_to_vec()
}

/// Root of an API: the public one, unless `variable` names another.
pub(crate) fn base_url(variable: &str, public: &str) -> String {
    let chosen = env::var(variable).unwrap_or_default();
    let chosen = if chosen.trim().is_empty() {
        public
    } else {
        chosen.trim()
    };
    chosen.trim_end_matches('/').to_owned()
}
