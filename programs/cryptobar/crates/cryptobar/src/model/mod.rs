//! Domain types. No I/O, no dependency on the network or on rendering.

mod coin;
mod currency;
mod decimals;
mod error;
#[cfg(test)]
pub(crate) mod fixtures;
mod quote;
mod range;

pub use coin::CoinId;
pub use currency::Currency;
pub use decimals::Decimals;
pub use error::ModelError;
pub use quote::{Quote, Trend};
pub use range::{Range, Series};
