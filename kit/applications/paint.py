#!/usr/bin/env -S python3 -B
import fcntl
import json
import os
import sys
from pathlib import Path

import documents
from desktop import Borders, Terminals
from vault import PaintedFile, Vault

CONFIG = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
STATE = Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local" / "state")
GENERATED = STATE / "quickshell" / "user" / "generated" / "terminal"
TEMPLATES = Path(__file__).resolve().parents[3] / "scripts" / "colors" / "terminal"


def theming_options():
    try:
        return json.loads((CONFIG / "illogical-impulse" / "config.json").read_text())["appearance"]["wallpaperTheming"]
    except (OSError, ValueError, KeyError, TypeError):
        return {}


def targets(vault):
    options = theming_options()
    applications = options.get("enableAppsAndShell", True)
    terminals = options.get("enableTerminal", True)
    generated = {
        name: PaintedFile(vault, name, GENERATED / name, documents.terminal(TEMPLATES / name))
        for name in ("kitty-theme.conf", "sequences.txt")
    }
    return [
        (Borders(vault, (CONFIG / "hypr" / "hyprland.lua").is_file()), applications),
        (PaintedFile(vault, "fuzzel", CONFIG / "fuzzel" / "fuzzel_theme.ini", documents.fuzzel), applications),
        (PaintedFile(vault, "gtk-3", CONFIG / "gtk-3.0" / "gtk.css", documents.gtk), applications),
        (PaintedFile(vault, "gtk-4", CONFIG / "gtk-4.0" / "gtk.css", documents.gtk), applications),
        (Terminals(*generated.values(), os.environ.get("II_MACHINES_TERMINALS", "/dev/pts")), terminals),
    ]


def main(action, palette="{}"):
    folder = STATE / "ii-machines" / "applications"
    folder.mkdir(parents=True, exist_ok=True)
    colours = json.loads(palette)
    with open(folder / "lock", "w") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        for target, wanted in targets(Vault(folder)):
            if action == "paint" and wanted:
                target.paint(colours)
            else:
                target.restore()


if __name__ == "__main__":
    if sys.argv[1:2] not in (["paint"], ["restore"]):
        sys.exit("usage: paint.py paint PALETTE | restore")
    main(*sys.argv[1:])
