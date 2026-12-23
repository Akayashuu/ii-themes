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

The tables come from the `module.json` files. Run `tools/reference.py` after changing one.

<!-- slots -->

### Bar

| Slot | Content | Receives |
|---|---|---|
| `bar.music` | music in the bar, clicks already handled | nothing |
| `bar.clock` | clock of the bar, horizontal or vertical | nothing |
| `bar.world` | scenery of the vertical bar, embers by default | `vitals`, `windows` |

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

### Crypto

| Slot | Content | Receives |
|---|---|---|
| `crypto.badge` | crypto in the bar, clicks already handled | nothing |
| `crypto.mark` | crypto coin of the vertical bar | `symbol`, `tone`, `alarmed` |
| `crypto.popup` | whole crypto popup | nothing |
| `crypto.scene` | animation of the crypto popup, standard look | `vitals` |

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

### Overview

| Slot | Content | Receives |
|---|---|---|
| `overview.scene` | landscape behind the `grid` layout | `vitals`, `relief` |
| `overview.realm` | whole overview | `atlas` |

### Promethee

| Slot | Content | Receives |
|---|---|---|
| `promethee.badge` | Promethee in the bar, clicks already handled | `pressed`, `holdDuration` |
| `promethee.mark` | Promethee emblem of the vertical bar | `lit`, `halted`, `progress` |
| `promethee.popup` | whole Promethee popup | nothing |
| `promethee.scene` | animation of the Promethee popup, standard look | `vitals` |

### Right sidebar

| Slot | Content | Receives |
|---|---|---|
| `sidebar.scene` | animation of the right sidebar, standard look | `vitals` |

<!-- /slots -->
