#!/usr/bin/env -S python3 -B
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def read_manifests(kit):
    return [json.loads(path.read_text()) for path in sorted(kit.glob("*/module.json"))]


def slot_table(manifest):
    rows = [
        f"| `{name}` | {slot['purpose']} | {', '.join(f'`{given}`' for given in slot['receives']) or 'nothing'} |"
        for name, slot in manifest["slots"].items()
    ]
    return "\n".join([f"### {manifest['title']}", "", "| Slot | Content | Receives |", "|---|---|---|", *rows])


def slot_tables(manifests):
    return "\n\n".join(slot_table(manifest) for manifest in manifests if manifest.get("slots"))


def surface_table(manifests):
    surfaces = [entry for manifest in manifests for entry in manifest.get("surfaces", {}).items()]
    rows = [f"| `{name}` | {surface['title']} |" for name, surface in sorted(surfaces)]
    return "\n".join(["| Key | Surface |", "|---|---|", *rows])


GENERATED = {"slots.md": ("slots", slot_tables), "settings.md": ("surfaces", surface_table)}


def rewritten(text, marker, content):
    beginning, end = f"<!-- {marker} -->", f"<!-- /{marker} -->"
    before, _, rest = text.partition(beginning)
    _, _, after = rest.partition(end)
    return f"{before}{beginning}\n\n{content}\n\n{end}{after}"


def current_pages(root):
    manifests = read_manifests(root / "kit")
    for name, (marker, describe) in GENERATED.items():
        page = root / "docs" / name
        yield page, rewritten(page.read_text(), marker, describe(manifests))


if __name__ == "__main__":
    for page, text in current_pages(ROOT):
        page.write_text(text)
        print(page, file=sys.stderr)
