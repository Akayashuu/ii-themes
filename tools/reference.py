#!/usr/bin/env -S python3 -B
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PAGE = ROOT / "docs" / "slots.md"
BEGINNING = "<!-- slots -->"
END = "<!-- /slots -->"


def module_section(manifest):
    rows = [
        f"| `{name}` | {slot['purpose']} | {', '.join(f'`{given}`' for given in slot['receives']) or 'nothing'} |"
        for name, slot in manifest["slots"].items()
    ]
    return "\n".join([f"### {manifest['title']}", "", "| Slot | Content | Receives |", "|---|---|---|", *rows])


def slot_tables(kit):
    manifests = [json.loads(path.read_text()) for path in sorted(kit.glob("*/module.json"))]
    return "\n\n".join(module_section(manifest) for manifest in manifests)


def rewritten(page, tables):
    before, _, rest = page.partition(BEGINNING)
    _, _, after = rest.partition(END)
    return f"{before}{BEGINNING}\n\n{tables}\n\n{END}{after}"


if __name__ == "__main__":
    PAGE.write_text(rewritten(PAGE.read_text(), slot_tables(ROOT / "kit")))
    print(PAGE, file=sys.stderr)
