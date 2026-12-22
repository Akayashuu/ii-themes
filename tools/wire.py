import re
import sys
from pathlib import Path

BAR = "modules/ii/bar/BarContent.qml"
VERTICAL_BAR = "modules/ii/verticalBar/VerticalBarContent.qml"
CONFIG = "modules/common/Config.qml"
IMPORT = "import qs.modules.kit.bar\n"

ANCHORS = {
    BAR: "sourceComponent: BarGroup {\n                    WeatherBar {}\n                }\n            }",
    VERTICAL_BAR: "BatteryIndicator {\n                visible: Battery.available\n                Layout.fillWidth: true\n                Layout.fillHeight: false\n            }",
}
ENTRIES = {
    BAR: "\n\n            BarModules {\n                Layout.leftMargin: 4\n            }",
    VERTICAL_BAR: "\n\n            BarModules {\n                Layout.fillWidth: true\n                Layout.fillHeight: false\n            }",
}
FORMER = {
    BAR: [
        r"\n\n            // (?:Focus session|Cryptocurrency prices)\n            Loader \{ // (?:promethee|cryptobar)\n.*?\n            \}(?=\n)",
    ],
    VERTICAL_BAR: [
        r"\n\n            HorizontalBarSeparator \{\n                visible: (?:prometheeLoader|cryptoLoader)\.active\n            \}(?=\n)",
        r"\n\n            // (?:Focus session|Cryptocurrency prices)\n            Loader \{ // (?:promethee|cryptobar)\n.*?\n            \}(?=\n)",
    ],
    CONFIG: [
        r"                property JsonObject (?:crypto|promethee): JsonObject \{ // (?:cryptobar|promethee)\n.*?\n                \}\n",
    ],
}


def unwired(name, text):
    for pattern in FORMER[name]:
        text = re.sub(pattern, "", text, flags=re.DOTALL)
    return text.replace(ENTRIES.get(name, IMPORT), "").replace(IMPORT, "")


def wired(name, text):
    anchor = ANCHORS[name]
    if text.count(anchor) != 1:
        sys.exit(f"Point d'ancrage introuvable dans {name}")
    return IMPORT + text.replace(anchor, anchor + ENTRIES[name])


def main(action, shell_dir):
    for name in FORMER:
        path = Path(shell_dir, name)
        text = unwired(name, path.read_text())
        if action == "add" and name in ANCHORS:
            text = wired(name, text)
        path.write_text(text)


main(*sys.argv[1:])
