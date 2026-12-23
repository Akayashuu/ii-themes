#!/usr/bin/env -S python3 -B
import fcntl
import json
import os
import shutil
import sys
from pathlib import Path

import documents
from desktop import Borders, Terminals
from prompt import starship
from scenery import Scenery
from vault import OwnFile, PaintedFile, Vault

HERE = Path(__file__).resolve().parent
CONFIG = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
STATE = Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local" / "state")
STARSHIP = Path(os.environ.get("STARSHIP_CONFIG") or Path.home() / ".config" / "starship.toml")
RUNTIME = Path(os.environ.get("XDG_RUNTIME_DIR") or STATE)
SHELF = STATE / "ii-themes" / "terminal"
GENERATED = STATE / "quickshell" / "user" / "generated" / "terminal"
TEMPLATES = HERE.parents[2] / "scripts" / "colors" / "terminal"
NOTHING = {"surfaces": {}, "palette": {}, "frame": []}
NO_PROMPT = {"edge": "plain", "linked": False, "glyph": "", "trouble": "", "inks": []}


def theming_options():
    try:
        return json.loads((CONFIG / "illogical-impulse" / "config.json").read_text())["appearance"]["wallpaperTheming"]
    except (OSError, ValueError, KeyError, TypeError):
        return {}


def application_targets(vault):
    return [
        Borders(vault, (CONFIG / "hypr" / "hyprland.lua").is_file()),
        PaintedFile(vault, "fuzzel", CONFIG / "fuzzel" / "fuzzel_theme.ini", documents.fuzzel),
        PaintedFile(vault, "gtk-3", CONFIG / "gtk-3.0" / "gtk.css", documents.gtk),
        PaintedFile(vault, "gtk-4", CONFIG / "gtk-4.0" / "gtk.css", documents.gtk),
    ]


def terminal_targets(vault, prompt, furniture):
    def kitty_extras(palette):
        return "\n" + documents.kitty_furniture(palette) + furniture

    kitty = PaintedFile(vault, "kitty-theme.conf", GENERATED / "kitty-theme.conf", documents.terminal(TEMPLATES / "kitty-theme.conf", kitty_extras))
    sequences = PaintedFile(vault, "sequences.txt", GENERATED / "sequences.txt", documents.terminal(TEMPLATES / "sequences.txt"))
    return [
        PaintedFile(vault, "starship", STARSHIP, starship(prompt)),
        OwnFile(vault, "greeting", CONFIG / "fish" / "conf.d" / "ii-themes.fish", (HERE / "greeting.fish").read_text()),
        Terminals(kitty, sequences, os.environ.get("II_THEMES_TERMINALS", "/dev/pts")),
    ]


def apply(targets, palette, wanted):
    for target in targets:
        if wanted:
            target.paint(palette)
        else:
            target.restore()


def main(order):
    folder = STATE / "ii-themes" / "applications"
    folder.mkdir(parents=True, exist_ok=True)
    options = theming_options()
    palette = {**order["palette"], "frame": order["frame"]}
    applications = order["surfaces"].get("applications", False) and options.get("enableAppsAndShell", True)
    terminal = order["surfaces"].get("terminal", False) and options.get("enableTerminal", True)
    with open(folder / "lock", "w") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        vault = Vault(folder)
        apply(application_targets(vault), palette, applications)
        if not terminal:
            apply(terminal_targets(vault, NO_PROMPT, ""), palette, False)
            shutil.rmtree(SHELF, ignore_errors=True)
            return
        scenery = Scenery(SHELF, RUNTIME / "ii-themes", HERE.parent, order)
        scenery.prepare()
        apply(terminal_targets(vault, order["prompt"], scenery.furniture()), scenery.dress({**palette, **order["sheet"]}), True)
        if scenery.missing:
            print(scenery.request())


if __name__ == "__main__":
    match sys.argv[1:]:
        case ["paint", order]:
            main(json.loads(order))
        case ["restore"]:
            main(NOTHING)
        case _:
            sys.exit("usage: paint.py paint ORDER | restore")
