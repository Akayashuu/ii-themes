# Crypto, extension for ii-themes

The prices of [cryptobar](../../programs/cryptobar/README.md) in the
illogical-impulse shell, drawn by the current theme.

It comes with ii-themes and shows up once the `cryptobar` command is
installed:

```sh
programs/cryptobar/install.sh
ii-themes apply
```

The command is looked for in `~/.local/bin`, `~/.cargo/bin`, then the `PATH`.

## Places

| Place | Content |
|---|---|
| Bar | active coin, price, curve and change. The popup lists every coin, the fired alerts and the portfolio |
| Right panel | the list of the watched coins |
| Search | the price of a coin, by name or symbol |
| Lock screen | the active coin. The portfolio is never shown there |
| Settings | shortcuts to the window, the chart and the refresh |

The Extensions page of the Settings window (`Super+I`) switches each one on or
off.

## Gestures in the bar

| Gesture | Effect |
|---|---|
| Hover | popup |
| Scroll | next or previous coin |
| Left click | cryptobar window |
| Right click | chart in a terminal |
| Middle click | refresh |

## Option

In `~/.config/ii-themes/config.json`, when the command lives elsewhere:

```json
{ "modules": { "crypto": { "binary": "/opt/cryptobar/bin/cryptobar" } } }
```

The coins, the currency and the alerts are those of
`~/.config/cryptobar/config.toml`, which the window edits.

## Drawing it in a theme

`dresses/<Theme>.qml` holds one costume per theme. The slots a theme can redraw
are `crypto.badge`, `crypto.mark`, `crypto.popup` and `crypto.scene`; their
content is in `module.json`, and the way to write one in the
[documentation of the extensions](../../docs/extensions.md).
