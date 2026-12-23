# Promethee, extension for ii-themes

The focus session of [Promethee](https://github.com/Akayashuu/promethee-linux)
in the bar of the illogical-impulse shell, drawn by the current theme.

It comes with ii-themes and shows up once the `promethee` command is
installed. The command is looked for in `~/.local/bin`, `~/.cargo/bin`, then
the `PATH`. The application answers on its control socket, and the badge sleeps
while it is closed.

## Gestures in the bar

| Gesture | Effect |
|---|---|
| Hover | popup: session, level, today and the week |
| Left click | start, pause or resume the session |
| Hold, or middle click | stop the session |
| Right click | dashboard |

While the application is closed, any click opens it.

## Options

In `~/.config/ii-themes/config.json`:

```json
{ "modules": { "promethee": { "binary": "/opt/promethee/promethee", "socket": "/run/user/1000/promethee/control.sock" } } }
```

## Drawing it in a theme

`dresses/<Theme>.qml` holds one costume per theme. The slots a theme can redraw
are `promethee.badge`, `promethee.mark`, `promethee.popup` and
`promethee.scene`; their content is in `module.json`, and the way to write one
in the [documentation of the extensions](../../docs/extensions.md).
