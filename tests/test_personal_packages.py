import json
import unittest

from sandbox import ShellTest

BROKEN = "import qs.modules.kit.core\n\nTheme {\n    accent: 3 +\n}\n"
FOREIGN = 'import qs.modules.kit.core\n\nTheme {\n    Override { slot: "kit.nowhere" }\n}\n'
SOUND = 'import qs.modules.kit.core\n\nTheme {\n    accent: "#f2a65a"\n}\n'
SUNNY = """import qs.modules.kit.core

Theme {
    Override {
        slot: "weather.badge"

        KitLabel {
            property bool warm
            text: warm ? "+" : "-"
        }
    }
}
"""
WEATHER = """import QtQuick
import qs.modules.kit.core

Slot {
    name: "weather.badge"
    given: ({ warm: true })
    fallback: Component {
        KitLabel {
            property bool warm
            text: warm ? Lang.tr("Warm") : Lang.tr("Cold")
        }
    }
}
"""
WEATHER_SLOTS = {"weather.badge": {"purpose": "weather in the bar", "receives": ["warm"]}}


class PersonalPackagesTest(ShellTest):
    def test_a_faulty_package_never_blocks_the_others(self):
        self.sandbox.write_theme("broken", BROKEN)
        self.sandbox.write_theme("foreign", FOREIGN)
        self.sandbox.write_theme("sound", SOUND)
        self.sandbox.write_theme("sunny", SUNNY)
        self.sandbox.kit("new", "fresh")
        (self.sandbox.settings / "themes" / "Legacy.qml").write_text(SOUND)
        self.sandbox.write_module("weather", WEATHER, WEATHER_SLOTS)
        self.sandbox.write_module("storm", "import QtQuick\n\nItem {\n", {})

        output = self.sandbox.kit("apply").stdout

        self.assertIn("broken does not compile, it is left out.", output)
        self.assertIn("storm does not compile, it is left out.", output)
        self.assertIn("foreign is ignored: it overrides a slot that does not exist.", output)
        self.assertEqual(
            self.published("themes", "broken", "foreign", "sound", "sunny", "fresh", "legacy"),
            {"sound", "sunny", "fresh", "legacy"},
        )
        self.assertEqual(self.published(".", "weather", "storm"), {"weather"})
        modules = json.loads((self.sandbox.shell / "modules" / "kit" / "modules.json").read_text())
        self.assertEqual(modules["weather"]["plugs"]["bar"], "weather/WeatherWidget.qml")

    def published(self, folder, *names):
        return {name for name in names if (self.sandbox.shell / "modules" / "kit" / folder / name).exists()}


if __name__ == "__main__":
    unittest.main()
