import json
import re

API = 3
MODULE_NAME = re.compile(r"[a-z][a-zA-Z0-9_]*")
PLACE_NAME = re.compile(r"[a-z]+(\.[a-z]+)*")
OVERRIDDEN_SLOT = re.compile(r'\bslot:\s*"([\w.]+)"')
DEFAULT_ICON = "extension"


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
    if not MODULE_NAME.fullmatch(path.parent.name):
        raise Rejection("its folder name must be letters and digits, starting in lower case")
    if not isinstance(manifest, dict) or not isinstance(manifest.get("api"), int):
        raise Rejection("its manifest gives no API version")
    if manifest["api"] > API:
        raise Rejection("it needs a newer version of the kit")
    return manifest


def is_text(value):
    return isinstance(value, str)


def is_text_list(value):
    return isinstance(value, list) and all(map(is_text, value))


def is_slot(value):
    return isinstance(value, dict) and is_text(value.get("purpose")) and is_text_list(value.get("receives"))


def is_outlet(value):
    return is_slot(value) and is_text(value.get("title", ""))


def is_surface(value):
    return isinstance(value, dict) and is_text(value.get("title")) and is_text(value.get("follows", ""))


def read_group(manifest, key, accepts, complaint):
    group = manifest.get(key, {})
    if not isinstance(group, dict) or not all(map(accepts, group.values())):
        raise Rejection(complaint)
    return group


def overridden_slots(sources):
    return {slot for source in sources for slot in OVERRIDDEN_SLOT.findall(source.read_text())}


def read_theme(folder, slots):
    manifest = read_manifest(folder / "theme.json")
    if not (folder / entry_name(folder.name)).is_file():
        raise Rejection("its main QML file is missing")
    if not is_text(manifest.get("title", "")) or not is_text_list(manifest.get("groups", [])):
        raise Rejection("its title or its groups have the wrong type")
    installed = {slot.partition(".")[0] for slot in slots}
    unknown = overridden_slots(folder.glob("*.qml")) - slots
    if any(slot.partition(".")[0] in installed for slot in unknown):
        raise Rejection("it overrides a slot that does not exist")
    return {
        "title": manifest.get("title") or folder.name[0].upper() + folder.name[1:],
        "author": manifest.get("author", ""),
        "groups": manifest.get("groups", []),
        "entry": f"{folder.name}/{entry_name(folder.name)}",
        "preview": f"{folder.name}/preview.png" if (folder / "preview.png").is_file() else "",
    }


def read_plugs(folder, manifest):
    plugs = read_group(manifest, "plugs", is_text, "its plugs have the wrong type")
    widget = manifest.get("widget", "")
    if not is_text(widget):
        raise Rejection("its plugs have the wrong type")
    if widget:
        plugs = {"bar": widget, **plugs}
    for source in plugs.values():
        if not (folder / source).resolve().is_relative_to(folder.resolve()) or not (folder / source).is_file():
            raise Rejection("one of its plugs has no QML file")
    return {outlet: f"{folder.name}/{source}" for outlet, source in plugs.items()}


def read_dresses(folder, slots):
    dresses = sorted(folder.glob("dresses/[A-Z]*.qml"))
    if overridden_slots(dresses) - slots.keys():
        raise Rejection("it dresses a slot that is not its own")
    return {dress.stem[0].lower() + dress.stem[1:]: f"{folder.name}/dresses/{dress.name}" for dress in dresses}


def read_module(folder):
    manifest = read_manifest(folder / "module.json")
    texts = [manifest.get("title", ""), manifest.get("icon", ""), manifest.get("layout", "")]
    if not all(map(is_text, texts)) or not is_text_list(manifest.get("requires", [])):
        raise Rejection("its title, its icon, its layout or its requirements have the wrong type")
    slots = read_group(manifest, "slots", is_slot, "its slots have the wrong type")
    outlets = read_group(manifest, "outlets", is_outlet, "its outlets have the wrong type")
    if not all(map(PLACE_NAME.fullmatch, outlets)):
        raise Rejection("its outlets must be named in lower case words separated by dots")
    return {
        "title": manifest.get("title") or folder.name,
        "icon": manifest.get("icon") or DEFAULT_ICON,
        "requires": manifest.get("requires", []),
        "layout": manifest.get("layout") or "machines",
        "plugs": read_plugs(folder, manifest),
        "slots": slots,
        "outlets": outlets,
        "surfaces": read_group(manifest, "surfaces", is_surface, "its surfaces have the wrong type"),
        "dresses": read_dresses(folder, slots),
    }
