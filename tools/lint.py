#!/usr/bin/env -S python3 -B
import json
import re
import shutil
import subprocess
import sys
import tempfile
from collections import namedtuple
from pathlib import Path

import packages
import reference
from sources import Script, line_of, unescape

ROOT = Path(__file__).resolve().parent.parent
REFERENCE_LANGUAGE = "fr"
TEXT_FILES = {".qml", ".sh", ".py", ".md", ".json", ".js", ".frag", ".service", ".path", ""}
SENTENCE = re.compile(r"[^\W\d_]{2,}[ ,!?'’]+[^\W\d_]{2,}|[À-ÖØ-öø-ÿ]| min\b|\d [hjd]\b")
LOG_PREFIX = "[ii-machines]"
CODE_PREFIXES = ("hl.dsp.", "https://", "bold ")
DASHES = re.compile("[\u2013\u2014]")
FUNCTIONAL_COMMENT = re.compile(r"//@ pragma |#!|#version |//@ ")
SHELL_COMMENT = re.compile(r"^\s*#(?!!)", re.MULTILINE)
SHELL_KEY = re.compile(r'\b(?:text|notify) "((?:\\.|[^"\\$])+)"')
REJECTION = re.compile(r'Rejection\("([^"]+)"\)|read_json\(\w[^,]*, "([^"]+)"\)')
TRANSLATED_BY_VARIABLE = {"Command", "Custom", "Now", "Yesterday"}
SURFACE = re.compile(r'\bsurface: "(\w+)"|\bSurfaces\.themed\("(\w+)"\)')
PLACE = re.compile(r"%\d")
LINK = re.compile(r'(?:\]\(|\b(?:src|href)=")([^)"#\s]*)(?:#[^)"]*)?[)"]')

Problem = namedtuple("Problem", "path line message")


class Project:
    def __init__(self, root):
        self.root = Path(root)
        self.kit = self.root / "kit"
        self.scripts = {path: Script(path.read_text()) for path in self._qml()}

    def _qml(self):
        return sorted(path for folder in ("kit", "overlay", "templates", "tools") for path in (self.root / folder).rglob("*.qml"))

    def tracked(self):
        command = ["git", "-C", self.root, "ls-files", "--cached", "--others", "--exclude-standard", "-z"]
        listed = subprocess.run(command, capture_output=True, text=True, check=True).stdout.split("\0")
        paths = [self.root / name for name in listed if name]
        return [path for path in paths if path.is_file() and path.suffix in TEXT_FILES]

    def shell(self):
        return [self.root / "ii-machines", *sorted(self.root.glob("cli/*.sh")), *sorted(self.root.glob("tests/**/*.sh"))]

    def python(self):
        return sorted([*self.root.glob("tools/*.py"), *self.root.glob("tests/*.py"), *self.kit.rglob("*.py")])

    def catalogue(self, language):
        return json.loads((self.kit / "translations" / f"{language}.json").read_text())

    def languages(self):
        return sorted(path.stem for path in self.kit.glob("translations/*.json"))

    def manifests(self, pattern):
        return {path: json.loads(path.read_text()) for path in sorted(self.kit.glob(pattern))}

    def declared(self, kind):
        return {name for manifest in self.manifests("*/module.json").values() for name in manifest.get(kind, {})}

    def jargon(self):
        return set((self.root / "tools" / "jargon.txt").read_text().splitlines())


def sentences(project):
    for path, script in project.scripts.items():
        for literal in script.keys():
            if literal.value:
                yield literal.value, path, literal.line
    for path in project.shell():
        source = path.read_text()
        for found in SHELL_KEY.finditer(source):
            yield unescape(found[1]), path, line_of(source, found.start())
    rejections = project.root / "tools" / "packages.py"
    source = rejections.read_text()
    for found in REJECTION.finditer(source):
        yield found[1] or found[2], rejections, line_of(source, found.start())
    for path, manifest in project.manifests("themes/*/theme.json").items():
        for name in [manifest["title"], *manifest.get("groups", [])]:
            yield name, path, 1
    for path, manifest in project.manifests("*/module.json").items():
        for surface in manifest.get("surfaces", {}).values():
            yield surface["title"], path, 1


def every_sentence_is_translated(project):
    known = project.catalogue(REFERENCE_LANGUAGE)
    reported = set()
    for sentence, path, line in sentences(project):
        if sentence not in known and sentence not in reported and re.search(r"[^\W\d_]", PLACE.sub("", sentence)):
            reported.add(sentence)
            yield Problem(path, line, f'"{sentence}" has no {REFERENCE_LANGUAGE} translation')


def every_translation_is_used(project):
    used = TRANSLATED_BY_VARIABLE | {sentence for sentence, *_ in sentences(project)}
    for language in project.languages():
        for sentence in project.catalogue(language):
            if sentence not in used:
                yield Problem(project.kit / "translations" / f"{language}.json", 1, f'"{sentence}" is not used any more')


def translations_keep_their_values(project):
    for language in project.languages():
        for sentence, translated in project.catalogue(language).items():
            longest = translated[-1] if isinstance(translated, list) else translated
            if set(PLACE.findall(sentence)) != set(PLACE.findall(longest)):
                yield Problem(project.kit / "translations" / f"{language}.json", 1, f'"{sentence}" loses or gains a value')


def visible_text_is_translatable(project):
    jargon = project.jargon()
    for path, script in project.scripts.items():
        for literal in script.untranslated():
            value = literal.value.strip(" ()/·")
            if value in jargon or value.startswith((LOG_PREFIX, *CODE_PREFIXES)):
                continue
            if SENTENCE.search(value):
                yield Problem(path, literal.line, f'"{value}" is written outside Lang.tr')


def slots_are_declared(project):
    declared, jargon = project.declared("slots"), project.jargon()
    modules = "|".join({name.partition(".")[0] for name in declared})
    looks_like_slot = re.compile(rf"(?:{modules})\.(?!js$|sh$)[a-z]+")
    for path, script in project.scripts.items():
        for literal in script.literals:
            if looks_like_slot.fullmatch(literal.value) and literal.value not in declared | jargon:
                yield Problem(path, literal.line, f'the slot "{literal.value}" is in no manifest')


def declared_slots_are_drawn(project):
    themes = project.kit / "themes"
    written = {literal.value for path, script in project.scripts.items() if themes not in path.parents for literal in script.literals}
    for path, manifest in project.manifests("*/module.json").items():
        for name in manifest.get("slots", {}):
            composed = name.removeprefix(path.parent.name)
            if name not in written and composed not in written:
                yield Problem(path, 1, f'nothing draws the slot "{name}"')


def surfaces_match_their_manifest(project):
    declared = project.declared("surfaces")
    used = set()
    for path in project.scripts:
        source = path.read_text()
        for found in SURFACE.finditer(source):
            name = found[1] or found[2]
            used.add(name)
            if name not in declared:
                yield Problem(path, line_of(source, found.start()), f'the surface "{name}" is in no manifest')
    for path, manifest in project.manifests("*/module.json").items():
        for name in manifest.get("surfaces", {}).keys() - used:
            yield Problem(path, 1, f'nothing dresses the surface "{name}"')


def reference_is_current(project):
    for page, text in reference.current_pages(project.root):
        if page.read_text() != text:
            yield Problem(page, 1, "the generated tables are outdated, run python3 tools/reference.py")


def packages_are_accepted(project):
    with tempfile.TemporaryDirectory() as folder:
        kit = Path(folder) / "kit"
        shutil.copytree(project.kit, kit)
        for path, reason in packages.index(kit):
            yield Problem(project.kit / path, 1, f"rejected: {reason}")


def code_has_no_comment(project):
    for path, script in project.scripts.items():
        for line, comment in script.comments:
            if not FUNCTIONAL_COMMENT.match(comment):
                yield Problem(path, line, "comment")
    for path in [*project.shell(), *project.python()]:
        source = path.read_text()
        for found in SHELL_COMMENT.finditer(source):
            yield Problem(path, line_of(source, found.start()), "comment")


def prose_has_no_dash(project):
    for path in project.tracked():
        source = path.read_text()
        for found in DASHES.finditer(source):
            yield Problem(path, line_of(source, found.start()), "dash used as punctuation")


def links_lead_somewhere(project):
    for path in project.tracked():
        if path.suffix != ".md":
            continue
        source = path.read_text()
        for found in LINK.finditer(source):
            if "://" not in found[1] and not (path.parent / found[1]).exists():
                yield Problem(path, line_of(source, found.start()), f"dead link to {found[1]}")


RULES = [
    every_sentence_is_translated,
    every_translation_is_used,
    translations_keep_their_values,
    visible_text_is_translatable,
    slots_are_declared,
    declared_slots_are_drawn,
    surfaces_match_their_manifest,
    reference_is_current,
    packages_are_accepted,
    code_has_no_comment,
    prose_has_no_dash,
    links_lead_somewhere,
]


def problems(root):
    project = Project(root)
    return [problem for rule in RULES for problem in rule(project)]


if __name__ == "__main__":
    found = problems(ROOT)
    for path, line, message in found:
        print(f"{path.relative_to(ROOT)}:{line}: {message}")
    sys.exit(1 if found else 0)
