import json
import re
import shutil
import sys
from pathlib import Path

from manifests import API, Rejection, check_translations, entry_name, read_module, read_theme

ROOT = Path(__file__).resolve().parent.parent
SHIPPED_HOMES = [ROOT / "kit", ROOT / "extensions"]
IMPORT_ROOT = "qs.modules.kit"
ROOT_TYPE = re.compile(r"^([A-Z]\w*)\s*\{", re.MULTILINE)
HIDDEN_FILES = shutil.ignore_patterns(".*")


def describe_types(folder, kit):
    lines = [f"module {'.'.join([IMPORT_ROOT, *folder.relative_to(kit).parts])}"]
    for source in sorted(folder.glob("[A-Z]*.qml")):
        prefix = "singleton " if source.read_text().startswith("pragma Singleton") else ""
        lines.append(f"{prefix}{source.stem} 1.0 {source.name}")
    (folder / "qmldir").write_text("\n".join(lines) + "\n")


def collect(kit, manifests, read):
    accepted, rejected = {}, []
    for manifest in manifests:
        folder = manifest.parent
        try:
            check_translations(folder)
            accepted[folder.name] = read(folder)
            describe_types(folder, kit)
        except Rejection as rejection:
            rejected.append((folder.relative_to(kit), rejection))
            shutil.rmtree(folder)
    return accepted, rejected


def order_of(manifest):
    shipped = [(home / manifest.parent.name).is_dir() for home in SHIPPED_HOMES]
    return [*shipped, True].index(True)


def misplaced(modules):
    places = {outlet for module in modules.values() for outlet in module["outlets"]}
    return [name for name, module in modules.items() if module["plugs"].keys() - places]


def refuse_misplaced(kit, modules):
    rejected = []
    while refused := misplaced(modules):
        for name in refused:
            del modules[name]
            rejected.append((Path(name), Rejection("it plugs into a place that does not exist")))
            shutil.rmtree(kit / name)
    return rejected


def write_json(path, content):
    path.write_text(json.dumps(content, ensure_ascii=False, indent=2) + "\n")


def merge_translations(kit):
    for packaged in sorted([*kit.glob("themes/*/translations/*.json"), *kit.glob("*/translations/*.json")]):
        shared = kit / "translations" / packaged.name
        known = json.loads(shared.read_text()) if shared.is_file() else {}
        write_json(shared, {**json.loads(packaged.read_text()), **known})


def owners_of(kit):
    names = [manifest.parent.name for manifest in kit.glob("themes/*/theme.json")]
    return {Path(entry_name(name)).stem: name for name in names}


def parent_of(source, owners):
    root = ROOT_TYPE.search(source.read_text())
    owner = owners.get(root.group(1)) if root else None
    return owner if owner != source.parent.name else None


def link_parents(kit, themes):
    owners = owners_of(kit)
    for theme in themes.values():
        theme["parent"] = parent_of(kit / "themes" / theme["entry"], owners) or ""


def index(kit):
    manifests = sorted(kit.glob("*/module.json"), key=lambda manifest: (order_of(manifest), manifest))
    modules, rejected_modules = collect(kit, manifests, read_module)
    misplaced_modules = refuse_misplaced(kit, modules)
    slots = {slot for module in modules.values() for slot in module["slots"]}
    themes, rejected_themes = collect(kit, sorted(kit.glob("themes/*/theme.json")), lambda folder: read_theme(folder, slots))
    link_parents(kit, themes)
    write_json(kit / "modules.json", modules)
    write_json(kit / "themes.json", themes)
    merge_translations(kit)
    return rejected_modules + misplaced_modules + rejected_themes


def wrap(source, kit):
    name = source.stem[0].lower() + source.stem[1:]
    folder = kit / "themes" / name
    shutil.rmtree(folder, ignore_errors=True)
    folder.mkdir(parents=True)
    shutil.copy(source, folder / entry_name(name))
    write_json(folder / "theme.json", {"api": API})
    return folder / entry_name(name)


def import_parent(source, owners):
    owner = parent_of(source, owners)
    if owner:
        text = source.read_text()
        start = ROOT_TYPE.search(text).start()
        source.write_text(text[:start] + f"import {IMPORT_ROOT}.themes.{owner}\n\n" + text[start:])


def gather_themes(kit, personal):
    for manifest in sorted(personal.glob("themes/*/theme.json")):
        shutil.copytree(manifest.parent, kit / "themes" / manifest.parent.name, dirs_exist_ok=True)
    wrapped = [wrap(source, kit) for source in sorted(personal.glob("themes/[A-Z]*.qml"))]
    owners = owners_of(kit)
    for source in wrapped:
        import_parent(source, owners)


def gather_modules(kit, folders):
    refused = []
    for folder in folders:
        if (kit / folder.name).exists():
            refused.append((Path(folder.name), Rejection("its name is already taken")))
        else:
            shutil.copytree(folder, kit / folder.name, ignore=HIDDEN_FILES)
    return refused


def gather(kit, personal, extensions=()):
    gather_themes(kit, personal)
    owned = sorted(manifest.parent for manifest in personal.glob("modules/*/module.json"))
    return gather_modules(kit, [*extensions, *owned])


def drop(kit, packages):
    for package in packages:
        target = kit / package
        if target.is_dir():
            shutil.rmtree(target)
        else:
            target.unlink(missing_ok=True)


def main(action, kit, *rest):
    kit = Path(kit)
    refused = []
    if action == "gather":
        personal, *extensions = map(Path, rest)
        refused = gather(kit, personal, extensions)
    elif action == "drop":
        drop(kit, rest)
    for folder, reason in refused + index(kit):
        print(f"{folder.name}\t{reason}")


if __name__ == "__main__":
    main(*sys.argv[1:])
