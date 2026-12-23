# Architecture

## Folders

| Folder | Content |
|---|---|
| `ii-themes`, `cli/` | command line, one file per responsibility |
| `kit/core` | contract of the themes (`Theme`, `Override`, `Slot`, `Skin`, `TerminalPrompt`), drawing base, `Surface`, `Lang`, `Settings` |
| `kit/controls` | buttons, fields, sliders, switches and tabs in the colours of the theme |
| `kit/outfit` | colours of the theme handed to the parts of the shell that keep their own drawing |
| `kit/applications` | the theme outside the shell: borders, fuzzel, GTK and the terminal (`prompt.py`, `scenery.py`, `greeting.fish`), kept reversible by `vault.py` |
| `kit/<module>` | one module each, with its `module.json` |
| `kit/themes/<name>` | one theme each, with its `theme.json` |
| `kit/translations` | catalogues |
| `extensions/<name>` | extensions that come with ii-themes, same contract as any other |
| `programs/cryptobar` | Rust program behind the crypto extension, with its own checks and releases |
| `overlay/` | files that replace those of the shell |
| `packaging/arch` | package for Arch Linux |
| `systemd/` | units that apply the kit after an update |
| `templates/` | starting points of `ii-themes new` and `ii-themes extension new` |
| `tools/` | packaging, compilation check, lint, reference, shaders |
| `tests/` | tests, run in a sandbox |

## Installation

1. A systemd path unit watches the folders of the shell, and those of your themes and extensions.
2. The shell is copied aside. The original files are restored in the copy, then the kit, your packages and the overlays are added.
3. `tools/packages.py` reads the manifests, refuses the invalid packages and writes `modules.json`, `themes.json` and one `qmldir` per folder.
4. The copy is compiled. A theme or a personal module that fails is removed, a Settings window that fails gives way to the one of the shell.
5. `tools/publish.py` writes the files that passed next to the old ones, then swaps them all at once. The running shell never sees a half installed kit.
6. The running shell is asked to reload, and its log tells whether it did. Qt cannot reload a file that gained an inline `component`: the shell then restarts, once the session is unlocked.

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

A window that holds a layer (`layer.enabled`, `ClippingRectangle`, live `ShaderEffectSource`) is drawn twice per change. `BarBody` therefore uses one only for rounded corners, and the `islands` and `horizon` bars only around their scenery.

The panels read their form from `Style.panelForm`. `WingPlan` turns it into the geometry shared by both sidebars, `Wing` paints the ground and the scenery, `SideStack` puts the sections in order. The other surfaces load one drawing per form: `NoticeFrame` for the notifications, `Indicator` for the volume and the brightness, `SeekerLine` for the search, `DockGround` for the dock and the tray of the floating widgets, `SessionLayout`, `MusicLayout`, `KeyboardGround`, `CaptureFrame` and `WidgetFrame` for the rest. A `Slot` with `shaped` ignores the drawing of the theme when `panelLook` imposes another form.

The lock screen keeps a single password field, whatever the form. `LockPlan` only gives positions and `LockGround` only paints behind, in a `Loader` of its own: a broken scenery leaves the field usable.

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
| `tests/run` | the same, plus a real installation, an update of the shell, an update of the kit under a running shell, an uninstallation, the Settings window driven in English and in French, the keyboard, the player and the notifications driven by a pointer, a crowded panel that opens without freezing the shell, the refusal of trapped content, and the Arch package |
| `tests/cost.py` | processor time spent when each theme arrives, then its share of a core against a budget. `--panels` opens each panel too |
| `tools/shaders.py` | compiles the shaders of `kit/shaders` |
| `tools/reference.py` | rewrites the tables of [slots.md](slots.md), [extensions.md](extensions.md) and [settings.md](settings.md) from the manifests |

The complete run copies the installed shell to a temporary folder and starts it on an invisible screen. It touches neither your settings nor your session. It needs `sway`.

`tests/machine` describes a bare Arch Linux with the latest illogical-impulse and nothing else. The same run in there shows what a new user gets, and the continuous integration plays it on every change:

```sh
docker build --tag ii-themes-machine tests/machine
docker run --rm --shm-size 1g --network none --volume "$PWD:/ii-themes:ro" ii-themes-machine /ii-themes/tests/run
```

## Release

1. Set `pkgver` in `packaging/arch/PKGBUILD`, commit, then tag `v<version>` and publish the release.
2. For the AUR, copy `packaging/arch` to the repository of the package, then run `updpkgsums` and `makepkg --printsrcinfo > .SRCINFO` there.
