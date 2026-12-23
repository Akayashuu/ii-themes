//! Number formatting for display. Pure functions, no I/O.

use crate::model::{Currency, Decimals};
use crate::numeric::saturating_index;

const THIN_SPACE: char = '\u{202f}';
const MAX_DECIMALS: u8 = 12;

/// Shown in place of a value the source does not provide.
pub const MISSING: &str = "—";

/// How the prices are written: their currency and their precision.
#[derive(Debug, Clone, Copy, Default, PartialEq, Eq)]
pub struct PriceFormat {
    /// Currency the prices are expressed in.
    pub currency: Currency,
    /// Decimals of an exact price.
    pub decimals: Decimals,
}

fn auto_decimals(value: f64) -> u8 {
    let magnitude = value.abs();
    if magnitude >= 1_000.0 {
        0
    } else if magnitude >= 1.0 {
        2
    } else if magnitude >= 0.01 {
        4
    } else if magnitude > 0.0 {
        let leading_zeros = saturating_index((-magnitude.log10()).floor(), 7);
        u8::try_from(leading_zeros.saturating_add(3)).unwrap_or(10)
    } else {
        2
    }
}

fn group_thousands(rendered: &str) -> String {
    let (int_part, rest) = match rendered.split_once('.') {
        Some((head, tail)) => (head, Some(tail)),
        None => (rendered, None),
    };
    let (sign, digits) = match int_part.strip_prefix('-') {
        Some(unsigned) => ("-", unsigned),
        None => ("", int_part),
    };

    let capacity = digits.len().saturating_add(digits.len() / 3);
    let mut grouped = String::with_capacity(capacity);
    for (index, ch) in digits.chars().enumerate() {
        let remaining = digits.len().saturating_sub(index);
        if index > 0 && remaining % 3 == 0 {
            grouped.push(THIN_SPACE);
        }
        grouped.push(ch);
    }

    let mut out = String::with_capacity(grouped.len().saturating_add(4));
    out.push_str(sign);
    out.push_str(&grouped);
    if let Some(tail) = rest {
        out.push('.');
        out.push_str(tail);
    }
    out
}

fn trim_zeros(rendered: &str) -> &str {
    if rendered.contains('.') {
        rendered.trim_end_matches('0').trim_end_matches('.')
    } else {
        rendered
    }
}

impl PriceFormat {
    /// Writes an exact price. A non-finite value yields [`MISSING`].
    #[must_use]
    pub fn price(self, value: f64) -> String {
        if !value.is_finite() {
            return MISSING.to_owned();
        }
        let amount = match self.decimals {
            Decimals::Auto => {
                let places = usize::from(auto_decimals(value));
                group_thousands(trim_zeros(&format!("{value:.places$}")))
            }
            Decimals::Fixed(places) => {
                let places = usize::from(places.min(MAX_DECIMALS));
                group_thousands(&format!("{value:.places$}"))
            }
        };
        self.with_symbol(&amount)
    }

    /// Writes a large amount compactly, for a market cap or a volume: there the
    /// exact figure adds nothing, but the order of magnitude does.
    #[must_use]
    pub fn compact(self, value: f64) -> String {
        if !value.is_finite() {
            return MISSING.to_owned();
        }
        let magnitude = value.abs();
        let (scaled, suffix) = if magnitude >= 1e12 {
            (value / 1e12, " T")
        } else if magnitude >= 1e9 {
            (value / 1e9, " B")
        } else if magnitude >= 1e6 {
            (value / 1e6, " M")
        } else if magnitude >= 1e3 {
            (value / 1e3, " k")
        } else {
            (value, "")
        };
        let amount = format!("{scaled:.2}");
        self.with_symbol(&format!("{}{suffix}", trim_zeros(&amount)))
    }

    fn with_symbol(self, amount: &str) -> String {
        format!("{amount}{THIN_SPACE}{}", self.currency.symbol())
    }
}

/// Formats a held quantity, without a currency. Unlike a price, a crypto
/// quantity is often fractional over several decimals: up to eight are kept,
/// without useless zeros.
#[must_use]
pub fn quantity(value: f64) -> String {
    if !value.is_finite() {
        return MISSING.to_owned();
    }
    group_thousands(trim_zeros(&format!("{value:.8}")))
}

/// Formats a change in percent, always signed. `None` or non-finite yields [`MISSING`].
#[must_use]
pub fn percent(value: Option<f64>) -> String {
    match value {
        Some(change) if change.is_finite() => {
            let rendered = format!("{:.1}", change.abs());
            let sign = if change < 0.0 { '-' } else { '+' };
            format!("{sign}{rendered}{THIN_SPACE}%")
        }
        _ => MISSING.to_owned(),
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use proptest::num::f64::ANY;

    const EUR: PriceFormat = PriceFormat {
        currency: Currency::Eur,
        decimals: Decimals::Auto,
    };

    fn pinned(places: u8) -> PriceFormat {
        PriceFormat {
            decimals: Decimals::Fixed(places),
            ..EUR
        }
    }

    #[test]
    fn quantities_carry_no_useless_zeros() {
        assert_eq!(quantity(2.0), "2");
        assert_eq!(quantity(0.5), "0.5");
        assert_eq!(quantity(0.000_123_45), "0.00012345");
        assert_eq!(quantity(1234.5), "1\u{202f}234.5");
        assert_eq!(quantity(f64::NAN), "—");
    }

    #[test]
    fn compact_amounts_by_order_of_magnitude() {
        assert_eq!(EUR.compact(1_500_000_000.0), "1.5 B\u{202f}€");
        assert_eq!(EUR.compact(2_000_000.0), "2 M\u{202f}€");
        assert_eq!(EUR.compact(999.0), "999\u{202f}€");
        assert_eq!(EUR.compact(f64::INFINITY), "—");
    }

    #[test]
    fn prices_use_a_thin_space_thousands_separator() {
        assert_eq!(EUR.price(108_420.0), "108\u{202f}420\u{202f}€");
        assert_eq!(EUR.price(3_912.5), "3\u{202f}912\u{202f}€");
        assert_eq!(EUR.price(942.37), "942.37\u{202f}€");
    }

    #[test]
    fn micro_asset_prices_stay_readable() {
        assert_eq!(EUR.price(0.000_042_1), "0.0000421\u{202f}€");
        assert_eq!(EUR.price(0.123_4), "0.1234\u{202f}€");
    }

    #[test]
    fn prices_with_pinned_decimals() {
        assert_eq!(pinned(2).price(108_420.0), "108\u{202f}420.00\u{202f}€");
        assert_eq!(pinned(0).price(1.5), "2\u{202f}€");
    }

    #[test]
    fn a_non_finite_price_yields_a_dash() {
        assert_eq!(EUR.price(f64::NAN), "—");
        assert_eq!(EUR.price(f64::INFINITY), "—");
    }

    #[test]
    fn percentages_signed_and_missing() {
        assert_eq!(percent(Some(2.14)), "+2.1\u{202f}%");
        assert_eq!(percent(Some(-0.44)), "-0.4\u{202f}%");
        assert_eq!(percent(Some(0.0)), "+0.0\u{202f}%");
        assert_eq!(percent(None), "—");
        assert_eq!(percent(Some(f64::NAN)), "—");
    }

    proptest::proptest! {
        #[test]
        fn price_never_panics(value in ANY, places in 0u8..12) {
            assert_ne!(EUR.price(value), "");
            assert_ne!(pinned(places).price(value), "");
        }

        #[test]
        fn percent_never_panics(value in ANY) {
            assert_ne!(percent(Some(value)), "");
        }
    }
}
