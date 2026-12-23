import json
import unittest

from sandbox import ROOT, SandboxedTest
from scenario import ScenarioTest

PROBE = ROOT / "tests" / "extensions" / "probe"


class ExtensionCommandTest(SandboxedTest):
    def add(self, *plugs):
        manifest = {"api": 2, "title": "Tide", "requires": ["a-command-nobody-has"], "plugs": {plug: "Tide.qml" for plug in plugs}}
        self.repository = self.sandbox.write_extension("tide", manifest, {"Tide.qml": "Item {}"})
        return self.sandbox.kit("extension", "add", str(self.repository))

    def registered(self):
        return (self.sandbox.settings / "extensions").read_text()

    def test_an_extension_is_added_from_its_repository(self):
        added = self.add("bar", "lock")
        self.assertEqual(added.returncode, 0, added.stderr)
        self.assertEqual(self.registered(), f"tide {self.repository}\n")
        self.assertIn("tide is added: bar, lock", added.stdout)
        self.assertIn("tide needs the a-command-nobody-has command", added.stdout)
        self.assertIn(f"tide  {self.repository}\n  bar, lock\n", self.sandbox.kit("extension").stdout)

    def test_a_chosen_bar_gains_and_loses_the_extension(self):
        self.sandbox.write_config({"bar": ["promethee"], "mine": 1})
        self.add("bar")
        self.assertEqual(self.sandbox.read_config(), {"bar": ["promethee", "tide"], "mine": 1})
        self.assertEqual(self.sandbox.kit("extension", "remove", "tide").returncode, 0)
        self.assertEqual(self.sandbox.read_config(), {"bar": ["promethee"], "mine": 1})
        self.assertEqual(self.registered(), "")

    def test_a_shipped_extension_is_listed_and_never_added_nor_removed(self):
        self.sandbox.write_config({"modules": {"crypto": {"binary": "/nowhere/cryptobar"}}})
        listed = self.sandbox.kit("extension").stdout
        self.assertIn("promethee  comes with ii-themes\n", listed)
        self.assertIn("crypto needs the /nowhere/cryptobar command", listed)
        copy = self.sandbox.write_extension("crypto", {"api": 2}, {})
        for arguments, reason in ((("add", str(copy)), "already comes with"), (("new", "crypto"), ""), (("remove", "crypto"), "the Extensions page")):
            with self.subTest(arguments):
                refused = self.sandbox.kit("extension", *arguments)
                self.assertEqual(refused.returncode, 2)
                self.assertIn(reason, refused.stderr)
        self.assertFalse((self.sandbox.settings / "extensions").exists() and self.registered())

    def test_an_extension_out_of_the_bar_leaves_it_alone(self):
        self.sandbox.write_config({"bar": []})
        self.add("sidebar.right")
        self.assertEqual(self.sandbox.read_config(), {"bar": []})

    def test_a_config_without_a_bar_stays_without_one(self):
        self.sandbox.write_config({"theme": "grok"})
        self.add("bar")
        self.assertEqual(self.sandbox.read_config(), {"theme": "grok"})

    def test_a_taken_name_a_lost_source_and_an_unknown_extension_are_refused(self):
        self.add("bar")
        impostor = self.sandbox.write_extension("promethee", {"api": 2}, {})
        for arguments in (("add", str(self.repository)), ("add", str(impostor)), ("add", "/nowhere"), ("remove", "nobody"), ("update", "nobody")):
            with self.subTest(arguments):
                self.assertEqual(self.sandbox.kit("extension", *arguments).returncode, 2)
        self.assertEqual(self.registered(), f"tide {self.repository}\n")

    def test_a_git_extension_is_cloned_updated_and_forgotten(self):
        self.add("bar")
        self.sandbox.kit("extension", "remove", "tide")
        self.publish_repository("first")
        address = f"https://forge.invalid/shore/{self.repository.name}.git"
        self.sandbox.environment.update({"GIT_CONFIG_COUNT": "1", "GIT_CONFIG_KEY_0": f"url.file://{self.repository.parent}/.insteadOf", "GIT_CONFIG_VALUE_0": "https://forge.invalid/shore/"})
        (self.repository.parent / f"{self.repository.name}.git").symlink_to(self.repository)
        checkout = self.sandbox.home / "data" / "ii-themes" / "extensions" / f"shore-{self.repository.name}"

        added = self.sandbox.kit("extension", "add", address)
        self.assertEqual(added.returncode, 0, added.stderr)
        self.assertEqual(self.registered(), f"tide {address}\n")
        self.assertTrue((checkout / "ii-themes" / "tide" / "module.json").is_file())

        (self.repository / "news").write_text("fresh")
        self.publish_repository("second")
        self.assertIn("tide is up to date", self.sandbox.kit("extension", "update").stdout)
        self.assertEqual((checkout / "news").read_text(), "fresh")

        self.sandbox.kit("extension", "remove", "tide")
        self.assertFalse(checkout.exists())

    def publish_repository(self, message):
        git = ("git", "-C", str(self.repository), "-c", "user.name=Test", "-c", "user.email=test@example.invalid")
        for command in (("init", "--quiet"), ("add", "--all"), ("commit", "--quiet", "--message", message)):
            done = self.sandbox.run(*git, *command)
            self.assertEqual(done.returncode, 0, done.stderr)

    def test_a_new_extension_is_ready_to_edit(self):
        self.sandbox.write_config({"bar": ["promethee"]})
        created = self.sandbox.kit("extension", "new", "tide")
        folder = self.sandbox.settings / "modules" / "tide"
        self.assertEqual(created.stdout.strip(), str(folder))
        manifest = json.loads((folder / "module.json").read_text())
        self.assertEqual(manifest["plugs"], {"bar": "TideWidget.qml", "settings": "TideSettings.qml"})
        self.assertTrue(all((folder / file).is_file() for file in manifest["plugs"].values()))
        self.assertEqual(self.sandbox.read_config(), {"bar": ["promethee", "tide"]})
        for name in ("tide", "promethee", "Two", "9lives", ""):
            with self.subTest(name):
                self.assertEqual(self.sandbox.kit("extension", "new", name).returncode, 2)


class ExtensionTest(ScenarioTest):
    def prepare(self):
        self.sandbox.kit("extension", "new", "fresh")
        (self.sandbox.settings / "config.json").write_text('{"theme": "grok", "bar": ["promethee"]}')
        self.applied = self.sandbox.kit("extension", "add", str(PROBE)).stdout

    def test_an_extension_plugs_wherever_it_declares(self):
        self.assertNotIn("does not compile", self.applied)
        self.assertNotIn("is ignored", self.applied)
        self.play("ExtensionScenario")


if __name__ == "__main__":
    unittest.main()
