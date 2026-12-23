# Slots

A slot is a part of the interface a [theme](themes.md) can redraw:

```qml
Override {
    slot: "bar.clock"

    KitLabel {
        text: DateTime.time
    }
}
```

The component receives the listed properties: declare those you need. Clicks and popups are handled by the module.

The slots of an [extension](extensions.md) are listed in its own `module.json`, and a theme redraws them the same way.

The tables come from the `module.json` files. Run `tools/reference.py` after changing one.

<!-- slots -->

### Left sidebar

| Slot | Content | Receives |
|---|---|---|
| `assistant.signal` | layer over the scenery of the left sidebar, from its top to the ground: shows that the assistant is answering | `vitals`, `ground` |

### Bar

| Slot | Content | Receives |
|---|---|---|
| `bar.music` | music in the bar, clicks already handled | nothing |
| `bar.clock` | clock of the bar, horizontal or vertical | nothing |
| `bar.world` | scenery of the vertical bar, embers by default | `vitals`, `windows` |
| `bar.horizon` | scenery of the horizontal bar melted into the screen, kit.strand by default | `vitals`, `clusters` |

### Keyboard shortcuts

| Slot | Content | Receives |
|---|---|---|
| `cheatsheet.map` | map of the keyboard: every key of keys ({ names, label, x, y, breadth }, in key widths) inside a span of columns by rows, the names in lit being the chosen shortcut and those in known having one | `keys`, `span`, `lit`, `known` |

### Clock

| Slot | Content | Receives |
|---|---|---|
| `clock.popup` | whole date popup | nothing |
| `clock.scene` | animation of the date popup, standard look | `vitals` |

### Kit

| Slot | Content | Receives |
|---|---|---|
| `kit.backdrop` | landscape behind the popups, the sidebar and the settings window | `vitals`, `relief`, `stations`, `sleepers`, `module` |
| `kit.wallpaper` | desktop wallpaper | `vitals`, `relief` |
| `kit.tile` | button of the right sidebar | `place`, `lit`, `hovered`, `pressed` |
| `kit.plate` | background of a panel | `place`, `hot`, `title` |
| `kit.meter` | gauge | `ratio`, `ink` |
| `kit.strand` | thin strip of landscape behind the horizontal bar and the dock, its ground at horizon | `vitals`, `horizon` |

### Wallpaper selector

| Slot | Content | Receives |
|---|---|---|
| `gallery.frame` | frame around one picture or folder of the wallpaper selector: declares where its content goes with an Item named opening | `place`, `held`, `worn` |

### Indicators

| Slot | Content | Receives |
|---|---|---|
| `indicators.scene` | animation of the volume and brightness window, 270 by 78 pixels, whose level is the value, `horizon` form only | `vitals` |

### Lock screen

| Slot | Content | Receives |
|---|---|---|
| `lock.scene` | whole lock screen behind the clock: asleep until a password is typed, stormy when it is wrong, its level grows with every character | `vitals` |

### Machines

| Slot | Content | Receives |
|---|---|---|
| `machines.popup` | whole machines popup | nothing |
| `machines.world` | one machine standing on the landscape | `machine`, `place` |
| `machines.card` | card of one machine, `machine` being its settings | `machine`, `active` |
| `machines.scene` | animation of one machine, standard look | `vitals` |

### Music

| Slot | Content | Receives |
|---|---|---|
| `music.popup` | whole music popup | nothing |
| `music.scene` | animation of the music popup, standard look | `vitals` |
| `music.player` | one card of the media player window, with its controls | `track` |

### Notifications

| Slot | Content | Receives |
|---|---|---|
| `notices.scene` | animation beside a notification, 270 by 78 pixels, cropped to its middle | `vitals` |
| `notices.emblem` | whole picture beside a notification, about 78 pixels high, `horizon` form only | `vitals`, `picture`, `icon`, `summary` |

### Overview

| Slot | Content | Receives |
|---|---|---|
| `overview.scene` | landscape behind the `grid` layout | `vitals`, `relief` |
| `overview.realm` | whole overview | `atlas` |

### Authentication

| Slot | Content | Receives |
|---|---|---|
| `polkit.sheet` | whole administrator password dialog: plea carries the message and prompt, plea.answer(text) submits, plea.cancel() gives up | `plea` |

### Session menu

| Slot | Content | Receives |
|---|---|---|
| `session.stage` | whole session menu: draws one SessionTile per entry of departure.choices, whose colour is its stone, and the farewell once departure.leaving is true | `departure`, `vitals` |

### Right sidebar

| Slot | Content | Receives |
|---|---|---|
| `sidebar.scene` | animation at the top of the sidebars and of the large windows, standard look | `vitals` |

### Screen capture

| Slot | Content | Receives |
|---|---|---|
| `capture.frame` | frame around the area being captured | `size`, `taken` |

### Crypto

| Slot | Content | Receives |
|---|---|---|
| `crypto.badge` | crypto in the bar, clicks already handled | nothing |
| `crypto.mark` | crypto coin of the vertical bar | `symbol`, `tone`, `alarmed` |
| `crypto.popup` | whole crypto popup | nothing |
| `crypto.scene` | animation of the crypto popup, standard look | `vitals` |

### Promethee

| Slot | Content | Receives |
|---|---|---|
| `promethee.badge` | Promethee in the bar, clicks already handled | `pressed`, `holdDuration` |
| `promethee.mark` | Promethee emblem of the vertical bar | `lit`, `halted`, `progress` |
| `promethee.popup` | whole Promethee popup | nothing |
| `promethee.scene` | animation of the Promethee popup, standard look | `vitals` |

<!-- /slots -->
