import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))

import lint
from projects import Extension, Kit
from sources import Script


def values(literals):
    return [literal.value for literal in literals]


class ScriptTest(unittest.TestCase):
    def test_every_branch_of_a_translated_sentence_is_a_key(self):
        script = Script('text: Lang.tr(asleep ? "Offline" : "Online", "value")')
        self.assertEqual(values(script.keys()), ["Offline", "Online"])
        self.assertEqual(script.untranslated(), [])

    def test_a_plural_is_known_by_its_plural_form(self):
        self.assertEqual(values(Script('Lang.many(tasks.length, "%1 task", "%1 tasks")').keys()), ["%1 tasks"])

    def test_a_sentence_inside_a_template_is_found(self):
        script = Script('text: `${name}, ${calm ? Lang.tr("all good.") : `${Lang.tr("busy")} now`}!`')
        self.assertEqual(sorted(values(script.keys())), ["all good.", "busy"])
        self.assertEqual(sorted(values(script.untranslated())), [" now", ", !"])

    def test_quotes_and_slashes_do_not_mislead_the_reader(self):
        script = Script('a: text.replace(/"/g, "x") / 2 // note\nb: "http://a.b"')
        self.assertEqual(values(script.literals), ["x", "http://a.b"])
        self.assertEqual(script.comments, [(1, "// note")])


class ProjectTest(unittest.TestCase):
    def test_the_project_follows_its_own_rules(self):
        self.assertEqual(lint.problems(Kit()), [])


class ExtensionRulesTest(unittest.TestCase):
    def problems(self, manifest, files):
        with tempfile.TemporaryDirectory() as root:
            folder = Path(root) / "tide"
            for name, content in {"module.json": json.dumps(manifest), **files}.items():
                (folder / name).parent.mkdir(parents=True, exist_ok=True)
                (folder / name).write_text(content)
            return lint.problems(Extension(folder))

    def test_an_extension_borrows_the_slots_and_the_sentences_of_the_kit(self):
        manifest = {"api": 2, "title": "Bar", "plugs": {"bar": "Tide.qml"}, "slots": {"tide.scene": {"purpose": "sea", "receives": []}}}
        files = {"Tide.qml": 'Item { Slot { name: "tide.scene" } Slot { name: "kit.plate" } Text { text: Lang.tr("Offline") } }', "translations/fr.json": "{}"}
        self.assertEqual(self.problems(manifest, files), [])

    def test_every_language_an_extension_ships_is_complete(self):
        manifest = {"api": 2, "title": "Bar", "plugs": {"bar": "Tide.qml"}}
        files = {"Tide.qml": 'Text { text: Lang.tr("High tide") }'}
        self.assertEqual(self.problems(manifest, files), [])
        self.assertEqual(
            self.problems(manifest, {**files, "translations/fr.json": '{"Low tide": "Marée basse"}'}),
            ['Tide.qml:1: "High tide" has no fr translation', 'translations/fr.json:1: "Low tide" is not used any more'],
        )

    def test_a_place_nobody_opens_and_a_slot_nobody_declares_are_reported(self):
        manifest = {"api": 2, "title": "Bar", "plugs": {"moon": "Tide.qml"}, "outlets": {"tide": {"purpose": "sea", "receives": []}}}
        self.assertEqual(
            self.problems(manifest, {"Tide.qml": 'Slot { name: "kit.sea" }'}),
            ['Tide.qml:1: the slot "kit.sea" is in no manifest', 'module.json:1: nothing opens the outlet "tide"', "module.json:1: rejected: it plugs into a place that does not exist"],
        )


if __name__ == "__main__":
    unittest.main()
