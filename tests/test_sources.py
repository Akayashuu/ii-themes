import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))

import lint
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
        problems = [f"{path.relative_to(ROOT)}:{line}: {message}" for path, line, message in lint.problems(ROOT)]
        self.assertEqual(problems, [])


if __name__ == "__main__":
    unittest.main()
