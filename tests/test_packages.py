import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))

import packages


class PackagesTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.kit = Path(folder.name) / "kit"
        self.personal = Path(folder.name) / "personal"
        self.write("kit/core/module.json", {"api": 1, "slots": {"kit.tile": {"purpose": "button", "receives": ["lit"]}}})

    def write(self, path, content):
        target = self.kit.parent / path
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(content if isinstance(content, str) else json.dumps(content))

    def write_theme(self, name="aurora", manifest=None, source="Theme {}\n", root="kit"):
        self.write(f"{root}/themes/{name}/theme.json", manifest or {"api": 1})
        self.write(f"{root}/themes/{name}/{packages.entry_name(name)}", source)

    def themes(self):
        return json.loads((self.kit / "themes.json").read_text())

    def rejections(self):
        return {folder.name: str(reason) for folder, reason in packages.index(self.kit)}

    def test_a_theme_is_indexed_with_its_manifest(self):
        self.write_theme(manifest={"api": 1, "title": "Northern lights", "groups": ["Space"]})
        self.assertEqual(self.rejections(), {})
        self.assertEqual(self.themes()["aurora"]["title"], "Northern lights")
        self.assertEqual(self.themes()["aurora"]["entry"], "aurora/Aurora.qml")

    def test_a_theme_without_a_title_takes_its_folder_name(self):
        self.write_theme()
        self.rejections()
        self.assertEqual(self.themes()["aurora"]["title"], "Aurora")

    def test_a_surface_is_indexed_with_its_module(self):
        surfaces = {"tray": {"title": "Tray"}}
        self.write("kit/tray/module.json", {"api": 1, "surfaces": surfaces})
        self.assertEqual(self.rejections(), {})
        self.assertEqual(json.loads((self.kit / "modules.json").read_text())["tray"]["surfaces"], surfaces)

    def test_a_malformed_surface_is_rejected(self):
        for surfaces in (["tray"], {"tray": "Tray"}, {"tray": {}}, {"tray": {"title": 3}}):
            with self.subTest(surfaces):
                self.write("kit/tray/module.json", {"api": 1, "surfaces": surfaces})
                self.assertEqual(self.rejections(), {"tray": "its surfaces have the wrong type"})

    def test_a_faulty_theme_is_removed_with_its_reason(self):
        faults = {
            "it needs a newer version of the kit": {"manifest": {"api": packages.API + 1}},
            "its manifest gives no API version": {"manifest": {"title": "Aurora"}},
            "its manifest is not valid JSON": {"manifest": "{"},
            "its title or its groups have the wrong type": {"manifest": {"api": 1, "groups": "Space"}},
            "it overrides a slot that does not exist": {"source": 'Theme { Override { slot: "kit.tiles" } }'},
        }
        for reason, fault in faults.items():
            with self.subTest(reason):
                self.write_theme(**fault)
                self.assertEqual(self.rejections(), {"aurora": reason})
                self.assertFalse((self.kit / "themes" / "aurora").exists())
                self.assertEqual(self.themes(), {})

    def test_a_theme_without_its_main_file_is_rejected(self):
        self.write("kit/themes/aurora/theme.json", {"api": 1})
        self.assertEqual(self.rejections(), {"aurora": "its main QML file is missing"})

    def test_a_module_with_a_malformed_slot_is_rejected(self):
        self.write("kit/weather/module.json", {"api": 1, "slots": {"weather.popup": "popup"}})
        self.assertEqual(self.rejections(), {"weather": "its slots have the wrong type"})

    def test_a_personal_theme_can_override_the_slot_of_a_personal_module(self):
        self.write("personal/modules/weather/module.json", {"api": 1, "slots": {"weather.popup": {"purpose": "popup", "receives": []}}})
        self.write_theme(source='Theme { Override { slot: "weather.popup" } }', root="personal")
        packages.gather(self.kit, self.personal)
        self.assertEqual(self.rejections(), {})
        self.assertIn("aurora", self.themes())

    def test_a_personal_module_never_replaces_one_of_the_kit(self):
        self.write("personal/modules/core/module.json", {"api": 1, "title": "Impostor", "slots": {}})
        packages.gather(self.kit, self.personal)
        self.rejections()
        self.assertIn("kit.tile", json.loads((self.kit / "modules.json").read_text())["core"]["slots"])

    def test_a_single_file_theme_still_works_and_finds_its_parent(self):
        self.write_theme(name="grok")
        self.write("personal/themes/Ember.qml", "import qs.modules.kit.core\n\nGrok {\n}\n")
        packages.gather(self.kit, self.personal)
        self.assertEqual(self.rejections(), {})
        self.assertIn("ember", self.themes())
        self.assertIn("import qs.modules.kit.themes.grok", (self.kit / "themes" / "ember" / "Ember.qml").read_text())

    def test_translations_of_a_package_never_replace_those_of_the_kit(self):
        self.write("kit/translations/fr.json", {"Paused": "En pause"})
        self.write_theme()
        self.write("kit/themes/aurora/translations/fr.json", {"Paused": "Stop", "Aurora": "Aurore"})
        self.assertEqual(self.rejections(), {})
        self.assertEqual(json.loads((self.kit / "translations" / "fr.json").read_text()), {"Paused": "En pause", "Aurora": "Aurore"})

    def modules(self):
        return json.loads((self.kit / "modules.json").read_text())

    def write_places(self):
        self.write("kit/bar/module.json", {"api": 2, "outlets": {"bar": {"title": "Bar", "purpose": "widget", "receives": []}}})

    def write_tide(self, root="kit", **manifest):
        self.write(f"{root}/tide/module.json", {"api": 2, **manifest})
        self.write(f"{root}/tide/Tide.qml", "Item {}\n")

    def test_a_module_plugs_into_a_declared_place(self):
        self.write_places()
        self.write_tide(plugs={"bar": "Tide.qml"}, requires=["tide"])
        self.assertEqual(self.rejections(), {})
        self.assertEqual(self.modules()["tide"]["plugs"], {"bar": "tide/Tide.qml"})
        self.assertEqual(self.modules()["tide"]["requires"], ["tide"])

    def test_the_former_widget_is_a_plug_of_the_bar(self):
        self.write_places()
        self.write_tide(widget="Tide.qml")
        self.assertEqual(self.rejections(), {})
        self.assertEqual(self.modules()["tide"]["plugs"], {"bar": "tide/Tide.qml"})

    def test_a_faulty_plug_is_rejected(self):
        self.write_places()
        self.write("kit/Outside.qml", "Item {}\n")
        faults = {
            "its plugs have the wrong type": ["bar"],
            "one of its plugs has no QML file": {"bar": "Nowhere.qml"},
            "it plugs into a place that does not exist": {"attic": "Tide.qml"},
        }
        for reason, plugs in [*faults.items(), ("one of its plugs has no QML file", {"bar": "../Outside.qml"})]:
            with self.subTest(plugs):
                self.write_tide(plugs=plugs)
                self.assertEqual(self.rejections(), {"tide": reason})
                self.assertFalse((self.kit / "tide").exists())

    def test_a_place_leaves_with_the_module_that_opened_it(self):
        self.write("kit/pier/module.json", {"api": 2, "plugs": {"attic": "Pier.qml"}, "outlets": {"pier": {"purpose": "boats", "receives": []}}})
        self.write("kit/pier/Pier.qml", "Item {}\n")
        self.write_tide(plugs={"pier": "Tide.qml"})
        self.assertEqual(self.rejections().keys(), {"pier", "tide"})

    def test_an_extension_dresses_its_own_slots_only(self):
        slots = {"tide.badge": {"purpose": "badge", "receives": []}}
        self.write_tide(slots=slots)
        self.write("kit/tide/dresses/Grok.qml", 'Dress { Override { slot: "tide.badge" } }')
        self.assertEqual(self.rejections(), {})
        self.assertEqual(self.modules()["tide"]["dresses"], {"grok": "tide/dresses/Grok.qml"})
        self.write("kit/tide/dresses/Grok.qml", 'Dress { Override { slot: "kit.tile" } }')
        self.assertEqual(self.rejections(), {"tide": "it dresses a slot that is not its own"})

    def test_the_kit_comes_first_then_shipped_extensions_then_the_others(self):
        self.write("kit/promethee/module.json", {"api": 2})
        self.write("elsewhere/abacus/module.json", {"api": 2})
        self.write("impostor/core/module.json", {"api": 2})
        refused = packages.gather(self.kit, self.personal, [self.kit.parent / "elsewhere" / "abacus", self.kit.parent / "impostor" / "core"])
        self.assertEqual([(str(folder), str(reason)) for folder, reason in refused], [("core", "its name is already taken")])
        self.assertEqual(self.rejections(), {})
        self.assertEqual(list(self.modules()), ["core", "promethee", "abacus"])

    def test_a_theme_for_an_absent_extension_is_accepted(self):
        self.write_theme(source='Theme { Override { slot: "tide.badge" } }')
        self.assertEqual(self.rejections(), {})

    def test_a_theme_knows_its_parent(self):
        self.write_theme(name="grok")
        self.write_theme(name="ember", source="Grok {\n}\n")
        self.assertEqual(self.rejections(), {})
        self.assertEqual({name: theme["parent"] for name, theme in self.themes().items()}, {"grok": "", "ember": "grok"})


if __name__ == "__main__":
    unittest.main()
