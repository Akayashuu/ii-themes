use std::fmt;

use serde::de::{Error, Unexpected, Visitor};
use serde::{Deserialize, Deserializer, Serialize, Serializer};

const AUTO: &str = "auto";

/// How many decimals a price is displayed with.
///
/// The configuration file spells it `"auto"` or an integer.
#[derive(Debug, Clone, Copy, Default, PartialEq, Eq)]
pub enum Decimals {
    /// Number of decimals derived from the order of magnitude.
    #[default]
    Auto,
    /// Exactly this many decimals.
    Fixed(u8),
}

impl fmt::Display for Decimals {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::Auto => f.write_str(AUTO),
            Self::Fixed(places) => write!(f, "{places}"),
        }
    }
}

impl Serialize for Decimals {
    fn serialize<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        match self {
            Self::Auto => serializer.serialize_str(AUTO),
            Self::Fixed(places) => serializer.serialize_u8(*places),
        }
    }
}

impl<'de> Deserialize<'de> for Decimals {
    fn deserialize<D: Deserializer<'de>>(deserializer: D) -> Result<Self, D::Error> {
        deserializer.deserialize_any(DecimalsVisitor)
    }
}

struct DecimalsVisitor;

impl DecimalsVisitor {
    fn fixed<E: Error>(places: impl TryInto<u8>) -> Result<Decimals, E> {
        places
            .try_into()
            .map(Decimals::Fixed)
            .map_err(|_out_of_range| E::custom("`decimals` must be between 0 and 255"))
    }
}

impl Visitor<'_> for DecimalsVisitor {
    type Value = Decimals;

    fn expecting(&self, formatter: &mut fmt::Formatter<'_>) -> fmt::Result {
        formatter.write_str("\"auto\" or a number of decimals")
    }

    fn visit_str<E: Error>(self, v: &str) -> Result<Self::Value, E> {
        if v == AUTO {
            Ok(Decimals::Auto)
        } else {
            Err(E::invalid_value(Unexpected::Str(v), &self))
        }
    }

    fn visit_i64<E: Error>(self, v: i64) -> Result<Self::Value, E> {
        Self::fixed(v)
    }

    fn visit_u64<E: Error>(self, v: u64) -> Result<Self::Value, E> {
        Self::fixed(v)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn both_spellings_are_read_and_written_back() {
        for (written, decimals) in [("\"auto\"", Decimals::Auto), ("3", Decimals::Fixed(3))] {
            assert_eq!(serde_json::from_str::<Decimals>(written).unwrap(), decimals);
            assert_eq!(serde_json::to_string(&decimals).unwrap(), written);
        }
    }

    #[test]
    fn anything_else_is_refused() {
        for refused in ["\"two\"", "-1", "300", "1.5", "true"] {
            serde_json::from_str::<Decimals>(refused).unwrap_err();
        }
    }
}
