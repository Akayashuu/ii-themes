use clap::ValueEnum;

/// How markup is handled in the output.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default, ValueEnum)]
pub enum Markup {
    /// Pango tags and escaped entities: what Waybar expects.
    #[default]
    Pango,
    /// Plain text, for bars that interpret no markup at all.
    #[value(alias = "plain")]
    None,
}

impl Markup {
    pub(super) fn escape(self, raw: &str) -> String {
        match self {
            Self::Pango => escape_pango(raw),
            Self::None => raw
                .chars()
                .map(|character| {
                    if character.is_control() {
                        ' '
                    } else {
                        character
                    }
                })
                .collect(),
        }
    }

    pub(super) fn bold(self, raw: &str) -> String {
        match self {
            Self::Pango => format!("<b>{raw}</b>"),
            Self::None => raw.to_owned(),
        }
    }

    pub(super) fn italic(self, raw: &str) -> String {
        match self {
            Self::Pango => format!("<i>{raw}</i>"),
            Self::None => raw.to_owned(),
        }
    }
}

/// Escapes the characters Pango would read as markup.
#[must_use]
pub fn escape_pango(raw: &str) -> String {
    let mut out = String::with_capacity(raw.len());
    for ch in raw.chars() {
        match ch {
            '&' => out.push_str("&amp;"),
            '<' => out.push_str("&lt;"),
            '>' => out.push_str("&gt;"),
            '\'' => out.push_str("&apos;"),
            '"' => out.push_str("&quot;"),
            character if character.is_control() => out.push(' '),
            character => out.push(character),
        }
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::render::waybar::fixtures::{quote, render, render_stale};

    #[test]
    fn pango_markup_is_escaped() {
        let module = render(&[quote("<b>&x", 1.0, Some(1.0))], 0, Markup::Pango);
        assert!(!module.text.contains("<b>"));
        assert!(module.text.contains("&lt;"));
        assert!(module.text.contains("&amp;"));
    }

    #[test]
    fn the_markup_free_mode_yields_no_tag_and_no_entity() {
        let quotes = vec![quote("<b>&x", 1.0, Some(1.0)), quote("eth", 2.0, Some(1.0))];
        let module = render_stale(&quotes, 0, Markup::None);
        for field in [&module.text, &module.tooltip] {
            assert!(!field.contains("<b>"), "leftover tag: {field}");
            assert!(!field.contains("<i>"), "leftover tag: {field}");
            assert!(!field.contains("&amp;"), "leftover entity: {field}");
        }
        assert!(module.text.contains("<B>&X"), "text: {}", module.text);
    }

    #[test]
    fn the_markup_free_mode_still_neutralises_controls() {
        let module = render(&[quote("a\nb", 1.0, Some(1.0))], 0, Markup::None);
        assert!(!module.text.contains('\n'));
    }

    #[test]
    fn control_characters_are_neutralised() {
        assert_eq!(escape_pango("a\nb"), "a b");
    }
}
