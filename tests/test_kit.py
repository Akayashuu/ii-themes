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


class BarTest(ScenarioTest):
    def test_the_bar_draws_every_extension(self):
        self.play("BarScenario")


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
