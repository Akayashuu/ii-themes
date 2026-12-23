# Extensions

An extension brings something new to the shell: the weather, a price, a build. It says in a manifest where it plugs in, and the kit does the rest: loading, frame, colours of the theme, switch in the Settings window, failure kept apart.

Two come with ii-themes and need no command to be added. They stay out of the shell until the command they show is installed:

| Extension | Shows | Needs |
|---|---|---|
| [`extensions/crypto`](../extensions/crypto/README.md) | bar, right panel, search, lock screen and settings | `cryptobar`, from [`programs/cryptobar`](../programs/cryptobar/README.md) |
| [`extensions/promethee`](../extensions/promethee/README.md) | bar | `promethee`, from [promethee-linux](https://github.com/Akayashuu/promethee-linux) |

The others live in their own repository. `extensions/crypto` is a complete example to start from, with a costume for every animated theme.

## Use one

```sh
ii-themes extension add https://example.org/weather
```

| Command | Effect |
|---|---|
| `ii-themes extension` | lists the extensions, the places they take and the commands they miss |
| `ii-themes extension add <address or folder>` | adds the extensions of a repository. A folder is read in place, an address is cloned |
| `ii-themes extension remove <name>` | removes one |
| `ii-themes extension update [name]` | fetches the cloned ones again |
| `ii-themes extension check <folder>` | checks the manifest, the slots and the translations of one |
| `ii-themes extension new <name>` | creates one in `~/.config/ii-themes/modules` and prints its folder |
| `ii-themes extension edit` | opens the list, one name and one source per line |

The Extensions page of the Settings window (`Super+I`) chooses where each one shows.

An extension is code that runs with your rights, like any other program. Only add those you trust. Nothing is updated without `update`.

## Write one

```sh
ii-themes extension new weather
ii-themes apply
```

The folder is watched: saving applies it again. To share it, move it to `ii-themes/weather` in a repository, which can be the one of the application it shows.

```
my-repository/
└── ii-themes/
    └── weather/
        ├── module.json
        ├── Weather.qml
        ├── WeatherWidget.qml
        ├── WeatherLine.qml
        ├── dresses/
        │   └── Grok.qml
        └── translations/
            └── fr.json
```

```json
{
  "api": 3,
  "title": "Weather",
  "icon": "partly_cloudy_day",
  "requires": ["curl"],
  "plugs": {
    "bar": "WeatherWidget.qml",
    "lock": "WeatherLine.qml"
  },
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
| `api` | version of the contract the extension was written for, required, `3` today. `1` and `2` are still accepted |
| `title` | name in the Settings window |
| `icon` | Material symbol, for its tab and its switches |
| `requires` | commands it needs, looked for in `~/.local/bin`, `~/.cargo/bin`, then the `PATH`. A missing one is reported. `modules.<name>.binary` in `config.json` replaces the first one, and `Commands.of(module, command, arguments)` finds it with the same rules. Open an application with `Quickshell.execDetached`: a `Process` would close it each time the shell reloads |
| `plugs` | where it plugs in: one QML file per [outlet](#outlets) |
| `slots` | parts a theme can redraw, each with its `purpose` and the properties it `receives` |
| `outlets` | places it opens to other extensions, see [Open an outlet](modules.md#open-an-outlet) |
| `layout` | composition of the landscape behind its popup: `machines`, `promethee` or `crypto` |

Its files see each other, and other extensions reach them with `import qs.modules.kit.weather`.

## Outlets

An outlet is a place of the shell an extension can fill. The host gives the width and the frame, the extension its height: with `implicitHeight: 0` the place disappears, frame included. Properties listed under Receives are set and kept up to date, so declare those you need as `required`.

<!-- outlets -->

| Outlet | Title | Content | Receives |
|---|---|---|---|
| `bar` | Bar | widget of the bar, horizontal or vertical, which opens its own popup | nothing |
| `clock` | Date window | block at the bottom of the date popup, in a frame that carries the title of the module | nothing |
| `desktop` | Desktop | layer over the wallpaper, as large as the screen | `deserted` |
| `lock` | Lock screen | line under the clock of the lock screen, display only: it receives neither clicks nor keys | nothing |
| `overview` | Search | strip under the search field of the overview | `query` |
| `settings` |  | settings of the module, in its panel of the Extensions page | nothing |
| `shell` |  | service without a place of its own: started with the shell, it opens its own windows if it has any | nothing |
| `sidebar.right` | Right panel | tab of the board at the bottom of the right sidebar, 180 pixels high; its handle(event) function, if it has one, receives the keys | nothing |

<!-- /outlets -->

An outlet with a title gets a switch in the Settings window. An extension that asks for an outlet nobody opens is refused, with the reason in a notification.

## Read data

`Feed` runs a command that prints one JSON message per line, and starts it again after `pause` when it stops.

```qml
pragma Singleton

import QtQuick
import Quickshell
import qs.modules.kit.core

Singleton {
    id: root
    property int degrees: 0

    Feed {
        command: ["weather", "--watch"]
        onReceived: message => root.degrees = message.degrees
    }
}
```

A singleton is shared by every place and every screen, so the command runs once.

| Element | Role |
|---|---|
| `Feed` | `command`, `active`, `pause` in milliseconds, `received(message)` and `garbled(line)` |
| `Settings.option("weather", "city")` | `modules.weather.city` in the [settings](settings.md), empty when absent |
| `Settings.save({ modules: { weather: { city } } })` | writes it, and leaves the other keys alone |
| `Lang` | sentences, plurals, dates and figures, see [Translations](translations.md) |

The key `places` of `modules.weather` belongs to the kit, which keeps the switches there.

## Draw

`Style.skin` holds the colours of the panels, and `Style.barInk` the one of the bar. `KitLabel`, `KitGauge`, `KitFact`, `KitPopup`, `KitScene` and `KitPanel` follow the theme on their own, and so do the buttons and fields of `qs.modules.kit.controls`.

`Slot` lets a theme redraw a part. It shows the version of the theme when there is one, and `fallback` otherwise:

```qml
import QtQuick
import qs.modules.kit.core

Slot {
    name: "weather.badge"
    given: ({ warm: Weather.degrees > 20 })
    fallback: Component {
        KitLabel {
            required property bool warm
            text: warm ? Lang.tr("Warm") : Lang.tr("Cold")
        }
    }
}
```

## Dress it for a theme

A theme cannot know every extension, so the extension brings its own costumes: `dresses/Grok.qml` is worn with the `grok` theme.

```qml
import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "weather.badge"

        KitLabel {
            required property bool warm
            text: warm ? "☼" : "☾"
        }
    }
}
```

A dress covers the slots of its own extension only. The theme has the last word when it redraws the same slot, and a variant such as `singularity` wears the dress of its parent when it has none. `Style.theme` gives the properties of the current theme.

## When it fails

| Problem | Result |
|---|---|
| invalid manifest, unknown outlet, name already taken | the extension is refused, with a notification |
| a file does not compile | the extension is left out before anything is published |
| a plug fails while the shell runs | this place stays empty, the others keep working |
| the source is gone | a notification at the next `apply`, the rest is installed |

`ii-themes extension check` runs the rules of the kit: declared slots, complete translations for each language you ship, no visible text outside `Lang`. It suits the continuous integration of your repository.

## Reinstall something else

A line of the list can also give an installer: `weather ~/dev/weather/install.sh`. It runs in the copy of the shell, given by `QS_DIR`, must be safe to run again and must write nowhere else.
