import shutil
import unittest

from sandbox import FRENCH, ROOT, SandboxedTest


class ThemeCommandTest(SandboxedTest):
    def test_choosing_a_theme_keeps_the_other_settings(self):
        self.sandbox.write_config({"theme": "grok", "mine": {"a": [1, 2]}})
        chosen = self.sandbox.kit("theme", "japan")
        self.assertEqual((chosen.returncode, chosen.stdout), (0, "Theme: japan\n"))
        self.assertEqual(self.sandbox.read_config(), {"theme": "japan", "mine": {"a": [1, 2]}})

    def test_an_unknown_theme_changes_nothing(self):
        refused = self.sandbox.kit("theme", "nowhere")
        self.assertEqual(refused.returncode, 2)
        self.assertIn("Unknown theme: nowhere", refused.stderr)
        self.assertEqual(self.sandbox.read_config()["theme"], "grok")

    def test_next_walks_through_every_theme_and_comes_back(self):
        names = [line[2:] for line in self.sandbox.kit("theme").stdout.splitlines()]
        self.assertEqual(names[-1], "random")
        self.sandbox.write_config({"theme": names[-2]})
        for expected in ("random", names[0], names[1]):
            self.sandbox.kit("theme", "next")
            self.assertEqual(self.sandbox.read_config()["theme"], expected)

    def test_a_draw_remembers_its_themes_until_it_is_reset(self):
        self.sandbox.kit("theme", "random", "space", "japan", "hour")
        self.assertEqual(self.sandbox.read_config()["random"], {"themes": ["space", "japan"], "every": "hour"})
        self.sandbox.kit("theme", "random", "day")
        self.assertEqual(self.sandbox.read_config()["random"], {"themes": ["space", "japan"], "every": "day"})
        self.sandbox.kit("theme", "random", "all")
        self.assertEqual(self.sandbox.read_config()["random"], {"themes": [], "every": "day"})


class NewCommandTest(SandboxedTest):
    def test_a_new_theme_can_be_chosen_at_once(self):
        created = self.sandbox.kit("new", "aurora")
        folder = self.sandbox.settings / "themes" / "aurora"
        self.assertEqual(created.stdout.strip(), str(folder))
        self.assertTrue((folder / "Aurora.qml").is_file())
        self.assertEqual(self.sandbox.kit("theme", "aurora").returncode, 0)

    def test_a_name_that_is_taken_or_malformed_is_refused(self):
        for name in ("grok", "random", "two words", "9lives", ""):
            with self.subTest(name):
                self.assertEqual(self.sandbox.kit("new", name).returncode, 2)


class RequirementTest(SandboxedTest):
    def test_missing_programs_are_named_before_anything_starts(self):
        available = self.sandbox.home / "available"
        available.mkdir()
        for name in ("bash", "dirname", "readlink", "jq"):
            (available / name).symlink_to(shutil.which(name))
        self.sandbox.environment["PATH"] = str(available)
        refused = self.sandbox.run(shutil.which("bash"), str(ROOT / "ii-themes"), "theme", "japan")
        self.assertEqual((refused.returncode, refused.stderr), (1, "Install these programs first: python3 rsync diff\n"))
        self.assertEqual(self.sandbox.read_config()["theme"], "grok")


class LanguageTest(SandboxedTest):
    language = FRENCH

    def test_messages_follow_the_language_of_the_session(self):
        self.assertEqual(self.sandbox.kit("theme", "japan").stdout, "Thème : japan\n")

    def test_the_language_chosen_in_ii_comes_first(self):
        chosen = self.sandbox.home / "config" / "illogical-impulse" / "config.json"
        chosen.parent.mkdir(parents=True)
        chosen.write_text('{"language": {"ui": "en_US"}}')
        self.assertEqual(self.sandbox.kit("theme", "japan").stdout, "Theme: japan\n")

    def test_a_personal_translation_wins(self):
        personal = self.sandbox.settings / "translations" / "fr.json"
        personal.parent.mkdir(parents=True)
        personal.write_text('{"Theme: %1": "Décor : %1"}')
        self.assertEqual(self.sandbox.kit("theme", "japan").stdout, "Décor : japan\n")


if __name__ == "__main__":
    unittest.main()
