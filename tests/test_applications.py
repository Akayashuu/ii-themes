import json
import os
import pty
import shutil
import sys
import unittest

from sandbox import ROOT, SandboxedTest

SOURCE = ROOT / "kit" / "applications"
sys.path.insert(0, str(SOURCE))

import tones

DARK = {
    "background": "#050505", "onBackground": "#ffffff", "onSurface": "#ffffff", "onSurfaceVariant": "#dddddd",
    "surfaceVariant": "#373737", "surfaceContainerLow": "#232323", "surfaceContainer": "#323232", "outline": "#bbbbbb",
    "outlineVariant": "#4b4b4b", "primary": "#6c9bff", "onPrimary": "#050505", "primaryContainer": "#1a2740",
    "secondaryContainer": "#373737", "onSecondaryContainer": "#ffffff", "error": "#ff5f6d", "onError": "#050505",
    "errorContainer": "#501f23", "onErrorContainer": "#ffffff", "success": "#5be58a", "successContainer": "#1e4a2d",
    "onSuccessContainer": "#ffffff", "frame": ["#2f55e8", "#e8ecff", "#ef4135"],
}
LIGHT = {**DARK, "background": "#fffaf0", "onBackground": "#2b2430", "primary": "#b3263c"}
FUZZEL = "[colors]\nbackground=131313dd\ntext=e2e2e2ff\nunknown=123456ff\n"
GTK = "@define-color accent_color #c2c1ff;\n@define-color accent_hover_color rgba(1, 2, 3, 0.08);\n@define-color mine #123456;\n@import \"thunar.css\";\n"
KITTY = "background #$term0 #\ncolor255 #$primary #\n"
SEQUENCES = "\033]11;[$alpha]#$term0 #\033\\"


class ApplicationsTest(SandboxedTest):
    def setUp(self):
        super().setUp()
        home = self.sandbox.home
        self.generated = home / "state" / "quickshell" / "user" / "generated" / "terminal"
        self.files = {
            home / "config" / "fuzzel" / "fuzzel_theme.ini": FUZZEL,
            home / "config" / "gtk-3.0" / "gtk.css": GTK,
            home / "config" / "gtk-4.0" / "gtk.css": GTK,
            self.generated / "kitty-theme.conf": "background #131313\n",
            self.generated / "sequences.txt": "former sequences",
        }
        self.fuzzel, self.gtk = list(self.files)[:2]
        templates = {"kitty-theme.conf": KITTY, "sequences.txt": SEQUENCES}
        for path, content in [*self.files.items(), *((self.sandbox.shell / "scripts/colors/terminal" / name, text) for name, text in templates.items())]:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(content)
        self.brush = self.sandbox.shell / "modules" / "kit" / "applications" / "paint.py"
        shutil.copytree(SOURCE, self.brush.parent, ignore=shutil.ignore_patterns("__pycache__"))

    def configure(self, **theming):
        folder = self.sandbox.home / "config" / "illogical-impulse"
        folder.mkdir(exist_ok=True)
        (folder / "config.json").write_text(json.dumps({"appearance": {"wallpaperTheming": theming}}))

    def brushed(self, *arguments):
        outcome = self.sandbox.run(sys.executable, "-B", str(self.brush), *arguments)
        self.assertEqual((outcome.returncode, outcome.stderr), (0, ""))

    def paint(self, palette=DARK):
        self.brushed("paint", json.dumps(palette))

    def restore(self):
        self.brushed("restore")

    def calls(self):
        return self.sandbox.calls.read_text() if self.sandbox.calls.exists() else ""

    def contents(self):
        return {path: path.read_text() for path in self.files}

    def test_the_theme_reaches_every_application(self):
        self.paint()
        self.assertEqual(self.fuzzel.read_text(), "[colors]\nbackground=050505dd\ntext=ffffffff\nunknown=123456ff\n")
        self.assertIn("accent_color #6c9bff;", self.gtk.read_text())
        self.assertIn("accent_hover_color rgba(108, 155, 255, 0.08);", self.gtk.read_text())
        self.assertIn('mine #123456;\n@import "thunar.css";', self.gtk.read_text())
        self.assertEqual((self.generated / "kitty-theme.conf").read_text(), "background #050505\ncolor255 #6c9bff\n")
        self.assertIn("pkill -USR1 -x kitty", self.calls())
        self.assertIn("2f55e8dd", self.calls())

    def test_restoring_gives_every_byte_back(self):
        self.paint()
        self.paint(LIGHT)
        self.restore()
        self.assertEqual(self.contents(), self.files)
        self.assertIn("hyprctl reload config-only", self.calls())

    def test_restoring_an_unpainted_desktop_touches_nothing(self):
        self.restore()
        self.assertEqual(self.contents(), self.files)
        self.assertEqual(self.calls(), "")

    def test_a_file_that_is_not_plain_utf8_survives(self):
        bytes_kept = b"[colors]\r\nbackground=131313dd\n# caf\xe9\n"
        self.fuzzel.write_bytes(bytes_kept)
        self.paint()
        self.assertIn(b"background=050505dd", self.fuzzel.read_bytes())
        self.restore()
        self.assertEqual(self.fuzzel.read_bytes(), bytes_kept)

    def test_a_linked_file_stays_a_link_with_its_mode(self):
        real = self.sandbox.home / "dotfiles.ini"
        self.fuzzel.rename(real)
        real.chmod(0o640)
        self.fuzzel.symlink_to(real)
        self.paint()
        self.assertTrue(self.fuzzel.is_symlink())
        self.assertEqual(real.stat().st_mode & 0o777, 0o640)
        self.assertIn("background=050505dd", real.read_text())
        self.assertEqual([path.name for path in real.parent.glob(".dotfiles*")], [])

    def test_a_file_changed_by_someone_else_is_left_alone(self):
        self.paint()
        self.fuzzel.write_text("[colors]\nbackground=abcdefff\n")
        self.restore()
        self.assertEqual(self.fuzzel.read_text(), "[colors]\nbackground=abcdefff\n")

    def test_a_regenerated_file_becomes_the_new_original(self):
        self.paint()
        self.fuzzel.write_text("[colors]\nbackground=abcdefff\n")
        self.paint()
        self.assertEqual(self.fuzzel.read_text(), "[colors]\nbackground=050505ff\n")
        self.restore()
        self.assertEqual(self.fuzzel.read_text(), "[colors]\nbackground=abcdefff\n")

    def test_the_theming_choices_of_the_shell_are_followed(self):
        self.paint()
        self.configure(enableTerminal=False, enableAppsAndShell=True)
        self.paint()
        self.assertEqual((self.generated / "sequences.txt").read_text(), "former sequences")
        self.assertNotEqual(self.fuzzel.read_text(), FUZZEL)
        self.configure(enableTerminal=False, enableAppsAndShell=False)
        self.paint()
        self.assertEqual(self.contents(), self.files)

    def test_open_terminals_change_at_once(self):
        ours, theirs = pty.openpty()
        self.addCleanup(os.close, ours)
        self.addCleanup(os.close, theirs)
        (self.sandbox.terminals / "7").symlink_to(os.ttyname(theirs))
        self.paint()
        self.assertIn(b"11;[100]#050505", os.read(ours, 4096))

    def test_an_older_hyprland_receives_keywords(self):
        self.paint()
        self.assertIn("keyword general:col.active_border", self.calls())
        folder = self.sandbox.home / "config" / "hypr"
        folder.mkdir()
        (folder / "hyprland.lua").touch()
        self.paint()
        self.assertIn("hyprctl eval hl.config(", self.calls())


class TerminalColoursTest(unittest.TestCase):
    def test_every_text_stays_readable(self):
        for palette in (DARK, LIGHT):
            colours = tones.terminal_colours(palette)
            self.assertEqual(len(colours), 16)
            for name in [f"term{index}" for index in range(1, 16)]:
                with self.subTest(name, background=palette["background"]):
                    self.assertGreaterEqual(tones.contrast(colours[name], palette["background"]), tones.DIM_CONTRAST)


if __name__ == "__main__":
    unittest.main()
