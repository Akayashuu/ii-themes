import json
import re
import shutil
import sys
from pathlib import Path

API = 1
IMPORT_ROOT = "qs.modules.kit"
NAME = re.compile(r"[a-z][a-zA-Z0-9_]*")
ROOT_TYPE = re.compile(r"^([A-Z]\w*)\s*\{", re.MULTILINE)
OVERRIDDEN_SLOT = re.compile(r'\bslot:\s*"([\w.]+)"')


class Rejection(Exception):
    pass


def entry_name(name):
    return f"{name[0].upper()}{name[1:]}.qml"


def read_json(path, complaint):
    try:
        return json.loads(path.read_text())
    except (OSError, ValueError):
        raise Rejection(complaint)


def check_translations(folder):
    for catalogue in folder.glob("translations/*.json"):
        if not isinstance(read_json(catalogue, "its translations are not valid JSON"), dict):
            raise Rejection("its translations are not valid JSON")


def read_manifest(path):
    manifest = read_json(path, "its manifest is not valid JSON")
    if not NAME.fullmatch(path.parent.name):
        raise Rejection("its folder name must be letters and digits, starting in lower case")
    if not isinstance(manifest, dict) or not isinstance(manifest.get("api"), int):
        raise Rejection("its manifest gives no API version")
    if manifest["api"] > API:
        raise Rejection("it needs a newer version of the kit")
    return manifest


def is_text_list(value):
    return isinstance(value, list) and all(isinstance(item, str) for item in value)


def read_theme(folder, slots):
    manifest = read_manifest(folder / "theme.json")
    if not (folder / entry_name(folder.name)).is_file():
        raise Rejection("its main QML file is missing")
    if not isinstance(manifest.get("title", ""), str) or not is_text_list(manifest.get("groups", [])):
        raise Rejection("its title or its groups have the wrong type")
    if any(slot not in slots for source in folder.glob("*.qml") for slot in OVERRIDDEN_SLOT.findall(source.read_text())):
        raise Rejection("it overrides a slot that does not exist")
    return {
        "title": manifest.get("title") or folder.name[0].upper() + folder.name[1:],
        "author": manifest.get("author", ""),
        "groups": manifest.get("groups", []),
        "entry": f"{folder.name}/{entry_name(folder.name)}",
        "preview": f"{folder.name}/preview.png" if (folder / "preview.png").is_file() else "",
    }


def is_slot(value):
    return isinstance(value, dict) and isinstance(value.get("purpose"), str) and is_text_list(value.get("receives"))


def is_surface(value):
    return isinstance(value, dict) and isinstance(value.get("title"), str)


def read_module(folder):
    manifest = read_manifest(folder / "module.json")
    widget = manifest.get("widget", "")
    slots = manifest.get("slots", {})
    surfaces = manifest.get("surfaces", {})
    if not isinstance(widget, str) or not isinstance(slots, dict) or not all(map(is_slot, slots.values())):
        raise Rejection("its widget or its slots have the wrong type")
    if not isinstance(surfaces, dict) or not all(map(is_surface, surfaces.values())):
        raise Rejection("its surfaces have the wrong type")
    if widget and not (folder / widget).is_file():
        raise Rejection("its main QML file is missing")
    return {
        "title": manifest.get("title", folder.name),
        "widget": f"{folder.name}/{widget}" if widget else "",
        "layout": manifest.get("layout", "machines"),
        "slots": slots,
        "surfaces": surfaces,
    }


def describe_types(folder, kit):
    lines = [f"module {'.'.join([IMPORT_ROOT, *folder.relative_to(kit).parts])}"]
    for source in sorted(folder.glob("[A-Z]*.qml")):
        prefix = "singleton " if source.read_text().startswith("pragma Singleton") else ""
        lines.append(f"{prefix}{source.stem} 1.0 {source.name}")
    (folder / "qmldir").write_text("\n".join(lines) + "\n")


def collect(kit, manifests, read):
    accepted, rejected = {}, []
    for manifest in sorted(manifests):
        folder = manifest.parent
        try:
            check_translations(folder)
            accepted[folder.name] = read(folder)
            describe_types(folder, kit)
        except Rejection as rejection:
            rejected.append((folder.relative_to(kit), rejection))
            shutil.rmtree(folder)
    return accepted, rejected


def write_json(path, content):
    path.write_text(json.dumps(content, ensure_ascii=False, indent=2) + "\n")


def merge_translations(kit):
    for packaged in sorted([*kit.glob("themes/*/translations/*.json"), *kit.glob("*/translations/*.json")]):
        shared = kit / "translations" / packaged.name
        known = json.loads(shared.read_text()) if shared.is_file() else {}
        write_json(shared, {**json.loads(packaged.read_text()), **known})


def index(kit):
    modules, rejected_modules = collect(kit, kit.glob("*/module.json"), read_module)
    slots = {slot for module in modules.values() for slot in module["slots"]}
    themes, rejected_themes = collect(kit, kit.glob("themes/*/theme.json"), lambda folder: read_theme(folder, slots))
    write_json(kit / "modules.json", modules)
    write_json(kit / "themes.json", themes)
    merge_translations(kit)
    return rejected_modules + rejected_themes


def owners_of(kit):
    return {source.stem: source.parent.name for source in kit.glob("themes/*/[A-Z]*.qml")}


def wrap(source, kit):
    name = source.stem[0].lower() + source.stem[1:]
    folder = kit / "themes" / name
    shutil.rmtree(folder, ignore_errors=True)
    folder.mkdir(parents=True)
    shutil.copy(source, folder / entry_name(name))
    write_json(folder / "theme.json", {"api": API})
    return folder / entry_name(name)


def import_parent(source, owners):
    text = source.read_text()
    root = ROOT_TYPE.search(text)
    owner = owners.get(root.group(1)) if root else None
    if owner and owner != source.parent.name:
        source.write_text(text[: root.start()] + f"import {IMPORT_ROOT}.themes.{owner}\n\n" + text[root.start() :])


def gather(kit, personal):
    for manifest in sorted(personal.glob("themes/*/theme.json")):
        shutil.copytree(manifest.parent, kit / "themes" / manifest.parent.name, dirs_exist_ok=True)
    for manifest in sorted(personal.glob("modules/*/module.json")):
        if not (kit / manifest.parent.name).exists():
            shutil.copytree(manifest.parent, kit / manifest.parent.name)
    wrapped = [wrap(source, kit) for source in sorted(personal.glob("themes/[A-Z]*.qml"))]
    owners = owners_of(kit)
    for source in wrapped:
        import_parent(source, owners)


def drop(kit, folders):
    for folder in folders:
        shutil.rmtree(kit / folder)


def main(action, kit, *rest):
    kit = Path(kit)
    if action == "gather":
        gather(kit, Path(*rest))
    elif action == "drop":
        drop(kit, rest)
    for folder, reason in index(kit):
        print(f"{folder.name}\t{reason}")


if __name__ == "__main__":
    main(*sys.argv[1:])
