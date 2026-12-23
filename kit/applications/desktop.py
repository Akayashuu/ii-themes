import os
import subprocess
from pathlib import Path

from tones import digits

FRAME_ANGLE = 45


def quietly(*command):
    try:
        subprocess.run(command, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=5, check=False)
    except (FileNotFoundError, subprocess.TimeoutExpired):
        pass


class Borders:
    MARK = "borders.painted"

    def __init__(self, vault, configured_in_lua):
        self.vault = vault
        self.configured_in_lua = configured_in_lua

    def paint(self, palette):
        self.vault.keep(self.MARK, "")
        frame = [f"rgba({digits(tone)}dd)" for tone in palette["frame"]]
        idle = f"rgba({digits(palette['outlineVariant'])}66)"
        backdrop = f"rgba({digits(palette['background'])}ff)"
        if self.configured_in_lua:
            colours = ", ".join(f'"{tone}"' for tone in frame)
            quietly(
                "hyprctl",
                "eval",
                f"hl.config({{ general = {{ col = {{ active_border = {{ colors = {{ {colours} }}, angle = {FRAME_ANGLE} }}, "
                f'inactive_border = "{idle}" }} }}, misc = {{ background_color = "{backdrop}" }} }})',
            )
        else:
            quietly(
                "hyprctl",
                "--batch",
                f"keyword general:col.active_border {' '.join(frame)} {FRAME_ANGLE}deg; "
                f"keyword general:col.inactive_border {idle}; keyword misc:background_color {backdrop}",
            )

    def restore(self):
        if self.vault.holds(self.MARK):
            self.vault.forget(self.MARK)
            quietly("hyprctl", "reload", "config-only")


class Terminals:
    def __init__(self, kitty, sequences, folder):
        self.kitty = kitty
        self.sequences = sequences
        self.folder = Path(folder)

    def paint(self, palette):
        self._refresh(self.kitty.paint(palette), self.sequences.paint(palette))

    def restore(self):
        self._refresh(self.kitty.restore(), self.sequences.restore())

    def _refresh(self, kitty_changed, sequences_changed):
        if kitty_changed:
            quietly("pkill", "-USR1", "-x", "kitty")
        if sequences_changed:
            self._speak(self.sequences.path.read_bytes())

    def _speak(self, message):
        for terminal in self.folder.glob("[0-9]*"):
            try:
                descriptor = os.open(terminal, os.O_WRONLY | os.O_NOCTTY | os.O_NONBLOCK)
            except OSError:
                continue
            try:
                os.write(descriptor, message)
            except OSError:
                pass
            finally:
                os.close(descriptor)
