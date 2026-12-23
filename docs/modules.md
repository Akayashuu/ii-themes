# Modules

A module brings data, a popup and, if it wants one, a widget in the bar. Every part goes through a slot, so that themes can redraw it.

## Add a module

```
~/.config/ii-machines/modules/weather/
├── module.json
├── Weather.qml
├── WeatherWidget.qml
└── translations/
    └── fr.json
```

```json
{
  "api": 1,
  "title": "Weather",
  "widget": "WeatherWidget.qml",
  "layout": "promethee",
  "slots": {
    "weather.badge": {
      "purpose": "weather in the bar",
      "receives": ["warm"]
    }
  }
}
```

| Key | Value |
|---|---|
| `api` | version of the contract the module was written for, required, `1` today |
| `title` | name in the Settings window |
| `widget` | file shown in the bar. Without it, the module cannot be placed there |
| `layout` | composition of the landscape behind its popup: `machines`, `promethee` or `crypto` |
| `slots` | parts a theme can redraw, each with its `purpose` and the properties it `receives` |

Then add `weather` to `bar` in the [settings](settings.md), or switch it on in the Settings window.

## Declare a slot

`Slot` shows the version of the theme when it has one, and `fallback` otherwise. `given` holds the properties listed in `receives`.

```qml
import QtQuick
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
```

`KitPopup` opens a popup over a widget, `KitScene`, `KitPanel`, `KitGauge`, `KitFact` and `KitLabel` build its content in the colours of the theme. `Settings.option("weather", "city")` reads `modules.weather.city` from the settings.

A module whose manifest is invalid, or whose widget does not compile, is left out with a notification. The name of a module of the kit cannot be taken.

## Replace a piece of the shell

A file in `overlay` takes the place of the file of the shell at the same path. The original stays next to it as `Upstream<File>` and serves as the standard look. [`overlay/modules/ii/bar/ClockWidget.qml`](../overlay/modules/ii/bar/ClockWidget.qml) shows the principle: a `Slot`, with the original in `fallback`.

An overlay must import something from `qs.modules.kit`. This is how the kit recognises its own files after an update.

## Reinstall something else

`~/.config/ii-machines/extensions` lists extensions from outside the kit, one per line: a name, then the path of the installer.

```
weather ~/dev/weather/install.sh
```

An installer must be safe to run again, and write only in the folder given by `QS_DIR`.
