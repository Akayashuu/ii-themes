import json
import re
import shutil
import subprocess
import tempfile
from pathlib import Path

import packages
import reference
from sources import Script, line_of, unescape

ROOT = Path(__file__).resolve().parent.parent
TEXT_FILES = {".qml", ".sh", ".py", ".md", ".json", ".js", ".frag", ".service", ".path", ""}
SHELL_KEY = re.compile(r'\b(?:text|notify) "((?:\\.|[^"\\$])+)"')
REJECTION = re.compile(r'(?:Rejection|read_json|read_group)\([^"\n]*(?:"\w+", \w+, )?"([^"]+ [^"]+)"\)')


class Project:
    def __init__(self, root, scripts):
        self.root = Path(root)
        self.scripts = {path: Script(path.read_text()) for path in sorted(scripts)}

    def catalogue(self, language):
        return json.loads((self.translations / f"{language}.json").read_text())

    def languages(self):
        return sorted(path.stem for path in self.translations.glob("*.json"))

    def modules(self):
        return {path: json.loads(path.read_text()) for path in self.manifests}

    def declared(self, kind):
        return {name for manifest in self.modules().values() for name in manifest.get(kind, {})}

    def drawings(self):
        return {literal.value for path, script in self.scripts.items() if not self.is_costume(path) for literal in script.literals}

    def written_sentences(self):
        for path, script in self.scripts.items():
            for literal in script.keys():
                if literal.value:
                    yield literal.value, path, literal.line
        for path, manifest in self.modules().items():
            if manifest.get("plugs"):
                yield manifest["title"], path, 1
            for place in [*manifest.get("surfaces", {}).values(), *manifest.get("outlets", {}).values()]:
                if "title" in place:
                    yield place["title"], path, 1


class Kit(Project):
    required_languages = ["fr"]
    translated_by_variable = {"Command", "Custom", "Now", "Yesterday"}

    def __init__(self, root=ROOT):
        root = Path(root)
        super().__init__(root, [path for folder in ("kit", "overlay", "templates", "tools") for path in (root / folder).rglob("*.qml")])
        self.kit = root / "kit"
        self.translations = self.kit / "translations"
        self.manifests = sorted(self.kit.glob("*/module.json"))

    def is_costume(self, path):
        return self.kit / "themes" in path.parents

    def texts(self):
        command = ["git", "-C", self.root, "ls-files", "--cached", "--others", "--exclude-standard", "-z"]
        listed = subprocess.run(command, capture_output=True, text=True, check=True).stdout.split("\0")
        paths = [self.root / name for name in listed if name]
        return [path for path in paths if path.is_file() and path.suffix in TEXT_FILES]

    def shell(self):
        return [self.root / "ii-themes", *sorted(self.root.glob("cli/*.sh")), *sorted(self.root.glob("tests/**/*.sh"))]

    def python(self):
        return sorted([*self.root.glob("tools/*.py"), *self.root.glob("tests/*.py"), *self.kit.rglob("*.py")])

    def jargon(self):
        return set((self.root / "tools" / "jargon.txt").read_text().splitlines())

    def known_sentences(self, language):
        return self.catalogue(language)

    def known(self, kind):
        return self.declared(kind)

    def sentences(self):
        yield from self.written_sentences()
        for path in self.shell():
            source = path.read_text()
            for found in SHELL_KEY.finditer(source):
                yield unescape(found[1]), path, line_of(source, found.start())
        for path in (self.root / "tools" / name for name in ("manifests.py", "packages.py")):
            source = path.read_text()
            for found in REJECTION.finditer(source):
                yield found[1], path, line_of(source, found.start())
        for path in sorted(self.kit.glob("themes/*/theme.json")):
            manifest = json.loads(path.read_text())
            for name in [manifest["title"], *manifest.get("groups", [])]:
                yield name, path, 1

    def rejections(self):
        with tempfile.TemporaryDirectory() as folder:
            kit = Path(folder) / "kit"
            shutil.copytree(self.kit, kit)
            return [(self.kit / path, reason) for path, reason in packages.index(kit)]

    def outdated_pages(self):
        return [page for page, text in reference.current_pages(self.root) if page.read_text() != text]


class Extension(Project):
    translated_by_variable = frozenset()

    def __init__(self, folder):
        folder = Path(folder).resolve()
        super().__init__(folder, folder.rglob("*.qml"))
        self.shipped = Kit()
        self.translations = folder / "translations"
        self.manifests = [folder / "module.json"]
        self.required_languages = self.languages()

    def is_costume(self, path):
        return self.root / "dresses" in path.parents

    def texts(self):
        return sorted(path for path in self.root.rglob("*") if path.is_file() and path.suffix in TEXT_FILES)

    def shell(self):
        return sorted(self.root.rglob("*.sh"))

    def python(self):
        return sorted(self.root.rglob("*.py"))

    def jargon(self):
        return self.shipped.jargon()

    def known_sentences(self, language):
        shipped = self.shipped.catalogue(language) if language in self.shipped.languages() else {}
        return {**shipped, **self.catalogue(language)}

    def known(self, kind):
        return self.shipped.declared(kind) | self.declared(kind)

    def drawings(self):
        return self.shipped.drawings() | super().drawings()

    def sentences(self):
        return self.written_sentences()

    def rejections(self):
        with tempfile.TemporaryDirectory() as folder:
            kit = Path(folder) / "kit"
            shutil.copytree(self.shipped.kit, kit)
            refused = packages.gather_modules(kit, [self.root]) + packages.index(kit)
            return [(self.root / "module.json", reason) for _, reason in refused]

    def outdated_pages(self):
        return []


def shipped_projects():
    return [Kit(), *(Extension(manifest.parent) for manifest in sorted(ROOT.glob("extensions/*/module.json")))]
