# Architecture

## Folders

| Folder | Content |
|---|---|
| `ii-themes`, `cli/` | command line, one file per responsibility |
| `kit/core` | contract of the themes (`Theme`, `Override`, `Slot`, `Skin`), drawing base, `Surface`, `Lang`, `Settings` |
| `kit/controls` | buttons, fields, sliders, switches and tabs in the colours of the theme |
| `kit/outfit` | colours of the theme handed to the parts of the shell that keep their own drawing |
| `kit/applications` | the same colours outside the shell, kept reversible by `vault.py` |
| `kit/<module>` | one module each, with its `module.json` |
| `kit/themes/<name>` | one theme each, with its `theme.json` |
| `kit/translations` | catalogues |
| `extensions/<name>` | extensions that come with ii-themes, same contract as any other |
| `programs/cryptobar` | Rust program behind the crypto extension, with its own checks and releases |
| `overlay/` | files that replace those of the shell |
| `systemd/` | units that apply the kit after an update |
| `templates/` | starting points of `ii-themes new` and `ii-themes extension new` |
| `tools/` | packaging, compilation check, lint, reference, shaders |
| `tests/` | tests, run in a sandbox |

## Installation

1. A systemd path unit watches the folders of the shell, and those of your themes and extensions.
2. The shell is copied aside. The original files are restored in the copy, then the kit, your packages and the overlays are added.
3. `tools/packages.py` reads the manifests, refuses the invalid packages and writes `modules.json`, `themes.json` and one `qmldir` per folder.
4. The copy is compiled. A theme or a personal module that fails is removed, a Settings window that fails gives way to the one of the shell.
5. Only the files that passed are published. The running shell never sees a half installed kit.

Extensions follow the same path, one by one. Those of `extensions/` are left out while the command they need is missing. Those of a git address are cloned into `~/.local/share/ii-themes/extensions`, those of a folder are read in place.

## Slots, outlets and surfaces

| Contract | Who draws | Declared in |
|---|---|---|
| [slot](slots.md) | the theme redraws a part of a module | `slots` of the module |
| [outlet](extensions.md#outlets) | an extension fills a place of the shell | `outlets` of the host, `plugs` of the extension |
| [surface](settings.md#surfaces) | the user chooses between the kit and the original | `surfaces` of the module |

The three meet in `modules.json`, written at installation.

## Animation

Every animation shares one metronome, `Pulse`, so that things that move together are drawn in the same frame. A component asks for its rhythm with `Beat { interval: 90; onTriggered: … }` instead of a repeating `Timer`. A `Beat` falls silent by itself when animations are turned off, and the metronome stops when nothing listens.

A window that holds a layer (`layer.enabled`, `ClippingRectangle`, live `ShaderEffectSource`) is drawn twice per change. `BarBody` therefore uses one only for rounded corners.

## Foreign content

Titles, notifications, the clipboard and web pages are written by others. The kit never trusts them:

| Content | Rule |
|---|---|
| labels and hints | `KitLabel` and `KitHint` show plain text, markup included |
| formatted notifications | `Foreign.markup()` keeps emphasis, lists, web links and local pictures, and drops everything else |
| links | `Foreign.open()` opens web and mail addresses only |
| pictures of notifications | `Foreign.picture()` accepts local files and icons only |
| icons of copied links | `Foreign.sites()` hands over the plain host, since the shell places it in a command line |

## API version

`api` in a manifest is the version of the contract: names of the slots and outlets, properties they receive, public properties of `kit/core`, keys of the manifests. It goes up when a change breaks an existing package, and the kit then refuses the packages that ask for more than it offers.

## Checks

| Command | Checks |
|---|---|
| `tools/lint.py` | translations, slots, outlets and surfaces declared and used, reference up to date, manifests, writing rules. Given a folder, it checks an extension |
| `tests/run quick` | manifests, packaging, command line, colours of the applications, in a few seconds |
| `tests/run` | the same, plus a real installation, an update of the shell, an uninstallation, the Settings window driven in English and in French, the keyboard, the player and the notifications driven by a pointer, and the refusal of trapped content |
| `tests/cost.py` | share of a processor core used by the shell under each theme, against a budget |
| `tools/shaders.py` | compiles the shaders of `kit/shaders` |
| `tools/reference.py` | rewrites the tables of [slots.md](slots.md), [extensions.md](extensions.md) and [settings.md](settings.md) from the manifests |

The complete run copies the installed shell to a temporary folder and starts it on an invisible screen. It touches neither your settings nor your session. It needs `sway`.
