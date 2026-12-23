# ii-machines

[Français](README.fr.md)

Themes and modules for [illogical-impulse](https://github.com/end-4/dots-hyprland) (Quickshell). One theme redraws the whole shell, from the bar to the lock screen, and colours the window borders, the terminal and the applications. The kit reinstalls itself after every update of the shell.

![The animated themes](docs/themes.webp)

## Install

```sh
./ii-machines install
```

`jq`, `python3` and a working illogical-impulse are required. `./ii-machines uninstall` puts every original file back.

## Use

| Command | Effect |
|---|---|
| `ii-machines theme` | lists the themes; `theme city` picks one, `theme next` moves on |
| `ii-machines theme random` | draws a theme; `theme random space japan hour` draws among two, every hour |
| `ii-machines new aurora` | creates the `aurora` theme and prints its folder |
| `ii-machines edit` | opens the settings, applied when saved |
| `ii-machines extensions` | opens the list of other extensions to reinstall |
| `ii-machines apply` | reinstalls what is missing, does nothing otherwise |

`Super+I` opens the same settings in a window, theme gallery included.

## Extend

A theme or a module is a folder with a JSON manifest. Drop it in `~/.config/ii-machines`, and it is checked, compiled apart, then published. A package that fails is left out with a notification, the rest keeps working.

| Page | Content |
|---|---|
| [Themes](docs/themes.md) | the 27 themes, and how to write one |
| [Slots](docs/slots.md) | every part a theme can redraw |
| [Modules](docs/modules.md) | adding a module, replacing a piece of the shell |
| [Translations](docs/translations.md) | adding or correcting a language |
| [Settings](docs/settings.md) | every key of `config.json`, and what each surface does |
| [Architecture](docs/architecture.md) | folders, installation, checks and tests |

The interface follows the language of the shell. English and French are complete.

## Check a change

```sh
tools/lint.py
tests/run
```
