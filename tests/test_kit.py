import time
import unittest
from importlib.util import find_spec

from sandbox import ROOT
from scenario import ScenarioTest

MEDIA_CALLS = ("Paused", "Playing", "next", "previous", "set Shuffle True", "raise", "seek 0.5")


class KitTest(ScenarioTest):
    def test_colours_foreign_content_and_animations(self):
        self.sandbox.write_wallpaper_colours({"primary": "#123456"})
        self.play("KitScenario")
        self.assertNotIn("pkexec", self.sandbox.calls.read_text())


class FocusTest(ScenarioTest):
    def test_a_crowded_panel_opens_without_freezing(self):
        self.play("FocusScenario")


class BarTest(ScenarioTest):
    def test_the_bar_draws_every_extension(self):
        self.play("BarScenario")

    def test_the_bar_takes_the_form_of_the_theme_or_the_chosen_one(self):
        self.play("BarFormScenario")

    def test_the_panels_take_the_form_of_the_theme_or_the_chosen_one(self):
        self.play("PanelFormScenario")

    def test_the_scenes_take_the_form_of_the_theme_or_the_chosen_one(self):
        self.play("SceneFormScenario")


class LaunchTest(ScenarioTest):
    def prepare(self):
        programs = self.sandbox.home / ".local" / "bin"
        programs.mkdir(parents=True)
        (programs / "promethee").symlink_to(ROOT / "tests" / "fakes" / "lasting")

    def test_promethee_outlives_the_shell_that_launched_it(self):
        self.play("LaunchScenario")
        time.sleep(6)
        self.assertIn("promethee outlived the shell", self.sandbox.calls.read_text().splitlines())


class BareKitTest(ScenarioTest):
    def prepare(self):
        self.sandbox.write_config({"theme": "grok", "modules": {name: {"binary": f"/nowhere/{name}"} for name in ("crypto", "promethee")}})

    def test_the_kit_stands_without_the_extensions_it_ships(self):
        self.assertFalse((self.sandbox.shell / "modules" / "kit" / "promethee").exists())
        self.assertFalse((self.sandbox.shell / "modules" / "kit" / "crypto").exists())
        self.play("BareKitScenario")


@unittest.skipUnless(find_spec("dbus") and find_spec("gi"), "needs dbus-python and python-gobject")
class TouchTest(ScenarioTest):
    def test_keyboard_player_and_notifications_answer_the_pointer(self):
        self.sandbox.environment["FAKE_PLAYER"] = str(ROOT / "tests" / "fakes" / "player.py")
        self.play("TouchScenario")
        calls = self.sandbox.calls.read_text().splitlines()
        keys = [call.split()[-1] for call in calls if call.startswith("ydotool")]
        self.assertEqual(sorted(keys[:6]), ["30:0", "30:1", "31:0", "31:1", "42:1", "54:0"])
        for call in MEDIA_CALLS:
            with self.subTest(call):
                self.assertIn(f"player {call}", calls)


if __name__ == "__main__":
    unittest.main()
