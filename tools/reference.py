#!/usr/bin/env -S python3 -B
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GALLERY_COLUMNS = 3


def read_manifests(root):
    manifests = [path for home in ("kit", "extensions") for path in sorted(root.glob(f"{home}/*/module.json"))]
    return [json.loads(path.read_text()) for path in manifests]


def received(place):
    return ", ".join(f"`{given}`" for given in place["receives"]) or "nothing"


def slot_table(manifest):
    rows = [f"| `{name}` | {slot['purpose']} | {received(slot)} |" for name, slot in manifest["slots"].items()]
    return "\n".join([f"### {manifest['title']}", "", "| Slot | Content | Receives |", "|---|---|---|", *rows])


def slot_tables(root):
    return "\n\n".join(slot_table(manifest) for manifest in read_manifests(root) if manifest.get("slots"))


def outlet_table(root):
    outlets = [entry for manifest in read_manifests(root) for entry in manifest.get("outlets", {}).items()]
    rows = [f"| `{name}` | {outlet.get('title', '')} | {outlet['purpose']} | {received(outlet)} |" for name, outlet in sorted(outlets)]
    return "\n".join(["| Outlet | Title | Content | Receives |", "|---|---|---|---|", *rows])


def surface_table(root):
    surfaces = [entry for manifest in read_manifests(root) for entry in manifest.get("surfaces", {}).items()]
    rows = [f"| `{name}` | {surface['title']} |" for name, surface in sorted(surfaces)]
    return "\n".join(["| Key | Surface |", "|---|---|", *rows])


def read_themes(root):
    themes = {path.parent.name: json.loads(path.read_text()) for path in root.glob("kit/themes/*/theme.json")}
    return sorted(themes.items(), key=lambda theme: (theme[1]["groups"][0], theme[0]))


def gallery_cell(name, title):
    picture = f"docs/gallery/{name}.webp"
    return f'<td align="center"><a href="{picture}"><img src="{picture}" alt="{title}"></a><br><b>{title}</b> <code>{name}</code></td>'


def gallery(root, catalogue):
    cells = [gallery_cell(name, catalogue.get(manifest["title"], manifest["title"])) for name, manifest in read_themes(root)]
    rows = [cells[start : start + GALLERY_COLUMNS] for start in range(0, len(cells), GALLERY_COLUMNS)]
    return "\n".join(["<table>", *("\n".join(["<tr>", *row, "</tr>"]) for row in rows), "</table>"])


def english_gallery(root):
    return gallery(root, {})


def french_gallery(root):
    return gallery(root, json.loads((root / "kit" / "translations" / "fr.json").read_text()))


GENERATED = {
    "README.md": ("gallery", english_gallery),
    "README.fr.md": ("gallery", french_gallery),
    "docs/slots.md": ("slots", slot_tables),
    "docs/extensions.md": ("outlets", outlet_table),
    "docs/settings.md": ("surfaces", surface_table),
}


def rewritten(text, marker, content):
    beginning, end = f"<!-- {marker} -->", f"<!-- /{marker} -->"
    before, _, rest = text.partition(beginning)
    _, _, after = rest.partition(end)
    return f"{before}{beginning}\n\n{content}\n\n{end}{after}"


def current_pages(root):
    for name, (marker, describe) in GENERATED.items():
        page = root / name
        yield page, rewritten(page.read_text(), marker, describe(root))


if __name__ == "__main__":
    for page, text in current_pages(ROOT):
        page.write_text(text)
        print(page, file=sys.stderr)
