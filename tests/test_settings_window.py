import unittest

from sandbox import ENGLISH, FRENCH
from scenario import ScenarioTest

CONFIG = {
    "theme": "grok",
    "mine": {"a": [1, 2]},
    "random": {"themes": [], "every": "popup", "mine": 1},
    "machines": [{"icon": "desktop_windows"}, {"name": "Remote", "host": "remote.invalid", "disks": ["/"]}],
}


class SettingsWindowTest(ScenarioTest):
    def play_settings(self):
        self.sandbox.write_config(CONFIG)
        self.play("SettingsWindowScenario")
        self.assertEqual(self.sandbox.read_config()["theme"], "tetris")
        self.assertIn("random_konachan_wall.sh", self.sandbox.calls.read_text())


class EnglishSettingsWindowTest(SettingsWindowTest):
    language = ENGLISH

    def test_every_setting_can_be_changed_in_english(self):
        self.play_settings()


class FrenchSettingsWindowTest(SettingsWindowTest):
    language = FRENCH

    def test_every_setting_can_be_changed_in_french(self):
        self.play_settings()


if __name__ == "__main__":
    unittest.main()
