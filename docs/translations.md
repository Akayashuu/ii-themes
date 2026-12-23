# Translations

No text of the interface is tied to a language. The English sentence is the key, a catalogue gives the others.

The language is the one chosen in the shell (`language.ui`), or the one of the system when it is on `auto`. Dates and days follow it too.

## Add or correct a language

Create `~/.config/ii-themes/translations/es.json`, or `kit/translations/es.json` to contribute it:

```json
{
  "Theme: %1": "Tema: %1",
  "%1 themes": ["%1 tema", "%1 temas"]
}
```

`es.json` serves every region, `es_MX.json` serves one and wins over it. Your own file wins over the one of the kit. A missing sentence falls back to the catalogue of the shell, then to English.

[`kit/translations/fr.json`](../kit/translations/fr.json) holds every sentence and is a good starting point. The command line reads the same files.

## Translate a theme or an extension

Its `translations` folder has the same format. If the kit already translates a sentence, the version of the kit is used.

## Write a text

| Call | Use |
|---|---|
| `Lang.tr("Theme: %1", name)` | sentence, with its values |
| `Lang.many(count, "%1 task", "%1 tasks")` | sentence with a number. The catalogue gives one form per plural of the language, under the plural key |
| `Lang.percent(42)` | percentage, spaced as the language wants |
| `Lang.duration(95)` | minutes, as `1 h 35` or `45 min` |
| `Lang.date(moment, "dddd d MMMM")` | date. The format itself can be translated |

In the command line, `text "Theme: %1" "$name"` prints and `notify` sends a notification.

`tools/lint.py` fails on a sentence without its French translation, on a translation nobody uses, on lost values and on visible text outside these calls. Words that are the same everywhere (`RAM`, `BTC`) are listed in [`tools/jargon.txt`](../tools/jargon.txt).
