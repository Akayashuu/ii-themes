use serde::{Deserialize, Serialize};

use super::ModelError;

/// Quote currency of every price.
#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, Hash, Serialize, Deserialize)]
#[serde(try_from = "String", into = "&'static str")]
pub enum Currency {
    /// Euro.
    #[default]
    Eur,
    /// United States dollar.
    Usd,
    /// Pound sterling.
    Gbp,
    /// Swiss franc.
    Chf,
    /// Canadian dollar.
    Cad,
    /// Japanese yen.
    Jpy,
    /// Bitcoin.
    Btc,
    /// Ether.
    Eth,
}

impl Currency {
    /// Every supported quote currency, in display order.
    pub const ALL: &[Self] = &[
        Self::Eur,
        Self::Usd,
        Self::Gbp,
        Self::Chf,
        Self::Cad,
        Self::Jpy,
        Self::Btc,
        Self::Eth,
    ];

    /// Reads a currency code, whatever its case.
    ///
    /// # Errors
    /// Returns [`ModelError::UnsupportedCurrency`] when the currency is not supported.
    pub fn parse(raw: &str) -> Result<Self, ModelError> {
        let code = raw.trim().to_ascii_lowercase();
        Self::ALL
            .iter()
            .copied()
            .find(|currency| currency.as_str() == code)
            .ok_or_else(|| ModelError::UnsupportedCurrency(raw.to_owned()))
    }

    /// The currency code, in lowercase.
    #[must_use]
    pub fn as_str(self) -> &'static str {
        match self {
            Self::Eur => "eur",
            Self::Usd => "usd",
            Self::Gbp => "gbp",
            Self::Chf => "chf",
            Self::Cad => "cad",
            Self::Jpy => "jpy",
            Self::Btc => "btc",
            Self::Eth => "eth",
        }
    }

    /// Display symbol of the currency.
    #[must_use]
    pub fn symbol(self) -> &'static str {
        match self {
            Self::Eur => "€",
            Self::Usd => "$",
            Self::Gbp => "£",
            Self::Chf => "CHF",
            Self::Cad => "CA$",
            Self::Jpy => "¥",
            Self::Btc => "₿",
            Self::Eth => "Ξ",
        }
    }
}

impl TryFrom<String> for Currency {
    type Error = ModelError;
    fn try_from(value: String) -> Result<Self, Self::Error> {
        Self::parse(&value)
    }
}

impl From<Currency> for &'static str {
    fn from(currency: Currency) -> Self {
        currency.as_str()
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_code_is_read_whatever_its_case() {
        assert_eq!(Currency::parse(" EUR ").unwrap(), Currency::Eur);
        assert_eq!(Currency::parse("usd").unwrap(), Currency::Usd);
    }

    #[test]
    fn an_unsupported_code_is_refused_with_the_supported_ones() {
        let failure = Currency::parse("xyz").unwrap_err().to_string();
        assert!(
            failure.ends_with("(supported: eur, usd, gbp, chf, cad, jpy, btc, eth)"),
            "unclear message: {failure}"
        );
    }

    #[test]
    fn a_currency_is_stored_as_its_code() {
        for currency in Currency::ALL {
            let stored = serde_json::to_string(currency).unwrap();
            assert_eq!(stored, format!("\"{}\"", currency.as_str()));
            assert_eq!(
                serde_json::from_str::<Currency>(&stored).unwrap(),
                *currency
            );
        }
    }
}
