# Settings

`~/.config/ii-themes/config.json`, see [`config.example.json`](../config.example.json). The Settings window (`Super+I`) writes the same file and leaves the other keys alone. If the file holds an error, the window says so and writes nothing.

## Look

| Key | Value |
|---|---|
| `theme` | name of a [theme](themes.md), `random`, or `promethee` for the plain dark card |
| `random` | `themes`: names to draw from, empty for every animated theme. `every`: `popup`, `hour` or `day` |
| `accent` | main colour, empty for the one of the theme |
| `animations` | `false` freezes the pixel art |

```json
"theme": "random",
"random": { "themes": ["space", "japan", "campfire"], "every": "hour" }
```

## Surfaces

`ii` always gives the original surface back.

| Key | Value |
|---|---|
| `barLook` | bar, on any edge of the screen: `theme`, `ii`, or one [form](themes.md#bar) for every theme: `strip`, `islands`, `horizon`, `capsule` |
| `barWidth` | width of the vertical bar, from 56 to 96 pixels, 64 by default |
| `panelLook` | form of everything the shell opens, from the sidebars to the lock screen: `theme`, or one [form](themes.md#panels) for every theme: `strip`, `islands`, `horizon`, `capsule` |
| `sidebar` | right sidebar and its Wi-Fi, Bluetooth, sound and night light pages: `theme` or `ii` |
| `settings` | Settings window: `theme` or `ii` |
| `overview` | `theme`, `ii`, or one layout for every theme: `orbit`, `quest`, `tubes`, `skyline`, `circuit`, `grid` |
| `wallpaper` | `theme`: animated, except behind a fullscreen window or the lock screen. `free`: animated on an empty workspace only. `still`: fixed image. `ii`: wallpaper of the shell |
| `launcher` | `true` brings back the button of the left sidebar, hidden by default |
| `surfaces` | the other pieces, `theme` or `ii` each |

```json
"surfaces": { "lock": "ii", "applications": "ii" }
```

<!-- surfaces -->

| Key | Surface |
|---|---|
| `applications` | Borders and apps |
| `assistant` | Left sidebar |
| `capture` | Screen capture |
| `cheatsheet` | Keyboard shortcuts |
| `dock` | Dock |
| `gallery` | Wallpaper selector |
| `indicators` | Volume and brightness |
| `keyboard` | On screen keyboard |
| `lock` | Lock screen |
| `notices` | Notifications |
| `player` | Media player |
| `polkit` | Administrator password |
| `session` | Session menu |
| `shell` | Rest of the shell |
| `terminal` | Terminal |
| `widgets` | Floating widgets |

<!-- /surfaces -->

`assistant` keeps the conversation of the shell, so it needs `shell` on `theme` too.

`terminal` dresses kitty and the terminals that read the sequences of the shell:

- the colours, and in kitty the landscape of the theme behind the text, veiled so that the text stays readable;
- the prompt, when `~/.config/starship.toml` exists;
- in fish and kitty, an animated postcard at the top of each new window of at least 80 columns and 22 lines. Your own `~/.config/fish/functions/fish_greeting.fish` wins over it.

Without a value, `terminal` follows `applications`. The landscape is drawn a few seconds after a theme change and kept in `~/.local/state/ii-themes/terminal`. Your options in `kitty.conf` win when they come after the generated file.

`applications` colours the window borders, fuzzel and GTK. For both, the originals are kept in `~/.local/state/ii-themes/applications` and come back with `ii` or `ii-themes uninstall`. A file changed by something else in the meantime is left alone. The switches of the shell for applications and terminals are followed. An open GTK application changes when it restarts, and Qt applications keep the colours of the wallpaper.

If the Settings window is on `ii`, `ii-themes edit` opens the file to go back.

## Modules

| Key | Value |
|---|---|
| `bar` | modules and [extensions](extensions.md) of the bar, in order. Without it, all of them show |
| `modules` | options of each module: `promethee.socket`, `promethee.binary` and `crypto.binary`, read when the shell starts, and those of your extensions |
| `modules.<name>.places` | places where an extension is turned off, for example `{ "lock": false }` |

## Machines

| Key | Value |
|---|---|
| `layout` | `columns` (side by side) or `rows` (stacked, one landscape each) |
| `refreshSeconds` | time between two readings |
| `metrics` | `ram`, `swap`, `cpu`, `disk`. The first one that is not a disk is highlighted |
| `fields` | `used`, `free`, `total`, `percent`. The first one is the big figure |
| `warnings` | alert threshold of each metric, in percent |
| `machines` | list of machines |

| Key of a machine | Value |
|---|---|
| `name` | name shown |
| `icon` | Material symbol |
| `host` | SSH alias, absent for the local machine |
| `disks` | `"auto"` or a list of mount points |
| `battery` | `false` hides the battery, shown when there is one |
| `scene` | animated theme of its own, in the standard look only |
| `metrics`, `fields` | same as above, for this machine only |

## Gestures of the vertical bar

| Part | Use |
|---|---|
| Workspaces | click to go, `+` opens the first free one, right click for the overview |
| Music | left opens the player, middle pauses, right plays the next track |
| Clock, Promethee, extensions, resources | hover for the popup |
| Tray | the arrow unfolds the hidden icons |
| Status | click on the volume or the microphone to mute, on the rest for the right sidebar |
| Free spaces | the wheel sets the brightness in the upper one, the volume in the lower one |

In the overview, a click opens a workspace or a window, a middle click closes the window, and a window can be dragged to another workspace. Typing starts the search.
