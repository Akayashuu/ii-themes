use gtk4::prelude::*;

use super::error::PopupError;

pub(super) fn typed_number(entry: &gtk4::Entry) -> Result<Option<f64>, PopupError> {
    let text = entry.text();
    let typed = text.trim();
    if typed.is_empty() {
        return Ok(None);
    }
    parse_number(typed)
        .map(Some)
        .ok_or_else(|| PopupError::NotANumber(typed.to_owned()))
}

fn parse_number(text: &str) -> Option<f64> {
    let compact = text.replace(['\u{202f}', '\u{a0}', ' '], "");
    let normalised = if compact.contains('.') {
        compact.replace(',', "")
    } else {
        compact.replace(',', ".")
    };
    normalised
        .parse::<f64>()
        .ok()
        .filter(|value| value.is_finite())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_quantity_is_typed_the_english_way_as_well_as_the_french_way() {
        assert_eq!(parse_number("0,25"), Some(0.25));
        assert_eq!(parse_number(" 1 234.5 "), Some(1234.5));
        assert_eq!(parse_number("1,234.5"), Some(1234.5));
        assert_eq!(parse_number("abc"), None);
        assert_eq!(parse_number("inf"), None);
    }
}
