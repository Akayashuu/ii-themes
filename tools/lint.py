#!/usr/bin/env -S python3 -B
import re
import sys
from collections import namedtuple

from projects import ROOT, Extension, shipped_projects
from sources import line_of

SENTENCE = re.compile(r"[^\W\d_]{2,}[ ,!?'’]+[^\W\d_]{2,}|[À-ÖØ-öø-ÿ]| min\b|\d [hjd]\b")
LOG_PREFIX = "[ii-themes]"
CODE_PREFIXES = ("hl.dsp.", "https://", "bold ", "ii-themes extension ")
DASHES = re.compile("[\u2013\u2014]")
FUNCTIONAL_COMMENT = re.compile(r"//@ pragma |#!|#version |//@ ")
KIT_IMPORT = "qs.modules.kit"
SHELL_COMMENT = re.compile(r"^\s*#(?!!)", re.MULTILINE)
SURFACE = re.compile(r'\bsurface: "(\w+)"|\bSurfaces\.themed\("(\w+)"\)')
OUTLET = re.compile(r'\boutlet: "([\w.]+)"|\bPlugs\.into\("([\w.]+)"\)|\bOutlet \{[^{}]*?\bname: "([\w.]+)"')
PLACE = re.compile(r"%\d")
LETTER = re.compile(r"[^\W\d_]")
LINK = re.compile(r'(?:\]\(|\b(?:src|href)=")([^)"#\s]*)(?:#[^)"]*)?[)"]')

Problem = namedtuple("Problem", "path line message")


def every_sentence_is_translated(project):
    for language in project.required_languages:
        settled = set(project.known_sentences(language))
        for sentence, path, line in project.sentences():
            if sentence not in settled and LETTER.search(PLACE.sub("", sentence)):
                settled.add(sentence)
                yield Problem(path, line, f'"{sentence}" has no {language} translation')


def every_translation_is_used(project):
    used = project.translated_by_variable | {sentence for sentence, *_ in project.sentences()}
    for language in project.languages():
        for sentence in project.catalogue(language):
            if sentence not in used:
                yield Problem(project.translations / f"{language}.json", 1, f'"{sentence}" is not used any more')


def translations_keep_their_values(project):
    for language in project.languages():
        for sentence, translated in project.catalogue(language).items():
            longest = translated[-1] if isinstance(translated, list) else translated
            if set(PLACE.findall(sentence)) != set(PLACE.findall(longest)):
                yield Problem(project.translations / f"{language}.json", 1, f'"{sentence}" loses or gains a value')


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
    slots = project.known("slots")
    accepted = slots | project.known("outlets") | project.jargon()
    modules = "|".join({name.partition(".")[0] for name in slots})
    looks_like_slot = re.compile(rf"(?:{modules})\.(?!js$|sh$)[a-z]+")
    for path, script in project.scripts.items():
        for literal in script.literals:
            if looks_like_slot.fullmatch(literal.value) and literal.value not in accepted:
                yield Problem(path, literal.line, f'the slot "{literal.value}" is in no manifest')


def declared_slots_are_drawn(project):
    drawn = project.drawings()
    for path, manifest in project.modules().items():
        for name in manifest.get("slots", {}):
            if name not in drawn and name.removeprefix(path.parent.name) not in drawn:
                yield Problem(path, 1, f'nothing draws the slot "{name}"')


def places_match_their_manifest(project, kind, pattern, complaint):
    known, used = project.known(kind), set()
    for path in project.scripts:
        source = path.read_text()
        for found in pattern.finditer(source):
            name = found[found.lastindex]
            used.add(name)
            if name not in known:
                yield Problem(path, line_of(source, found.start()), f'"{name}" is not one of the {kind} of a manifest')
    for path, manifest in project.modules().items():
        for name in manifest.get(kind, {}).keys() - used:
            yield Problem(path, 1, f'{complaint} "{name}"')


def surfaces_match_their_manifest(project):
    return places_match_their_manifest(project, "surfaces", SURFACE, "nothing dresses the surface")


def outlets_match_their_manifest(project):
    return places_match_their_manifest(project, "outlets", OUTLET, "nothing opens the outlet")


def reference_is_current(project):
    for page in project.outdated_pages():
        yield Problem(page, 1, "the generated tables are outdated, run python3 tools/reference.py")


def packages_are_accepted(project):
    for path, reason in project.rejections():
        yield Problem(path, 1, f"rejected: {reason}")


def overlays_are_recognised(project):
    for path in project.scripts:
        if path.is_relative_to(ROOT / "overlay") and KIT_IMPORT not in path.read_text():
            yield Problem(path, 1, f"an overlay without {KIT_IMPORT} is taken for a file of the shell")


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
    for path in project.texts():
        source = path.read_text()
        for found in DASHES.finditer(source):
            yield Problem(path, line_of(source, found.start()), "dash used as punctuation")


def links_lead_somewhere(project):
    for path in project.texts():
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
    outlets_match_their_manifest,
    reference_is_current,
    packages_are_accepted,
    overlays_are_recognised,
    code_has_no_comment,
    prose_has_no_dash,
    links_lead_somewhere,
]


def problems(project, seen_from=None):
    base = seen_from or project.root
    return [f"{path.relative_to(base)}:{line}: {message}" for rule in RULES for path, line, message in rule(project)]


def shipped_problems():
    return [problem for project in shipped_projects() for problem in problems(project, ROOT)]


def main(folders):
    found = [problem for folder in folders for problem in problems(Extension(folder))] if folders else shipped_problems()
    print("\n".join(found), end="\n" if found else "")
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
