pragma Singleton

import QtQuick
import Quickshell
import qs.modules.kit.core
import qs.services

Singleton {
    id: root
    readonly property var modifiers: ["Shift", "Caps", "Ctrl", "Alt", "Mod2", "Mod3", "Super", "Mod5"]
    readonly property var order: ["Super", "Ctrl", "Alt", "Shift", "Caps", "Mod2", "Mod3", "Mod5"]
    readonly property var usualNames: ({
        "return": "Enter",
        "escape": "Esc",
        "slash": "/",
        "hash": "#",
        "period": ".",
        "comma": ",",
        "minus": "-",
        "equal": "=",
        "mouse_up": Lang.tr("Scroll down"),
        "mouse_down": Lang.tr("Scroll up"),
        "mouse:272": Lang.tr("Left click"),
        "mouse:273": Lang.tr("Right click"),
        "mouse:274": Lang.tr("Middle click"),
        "mouse:275": Lang.tr("Back button"),
        "mouse:276": Lang.tr("Forward button")
    })
    readonly property var all: distinct(HyprlandKeybinds.keybinds.filter(bind => bind.has_description).map(read))
    readonly property var groups: [...new Set(all.map(shortcut => shortcut.group))].map(name => ({ name, count: all.filter(shortcut => shortcut.group === name).length })).sort((one, other) => other.count - one.count)
    readonly property var known: [...new Set(all.map(shortcut => shortcut.lit[shortcut.lit.length - 1]))]

    function read(bind) {
        const held = order.filter(name => bind.modmask & 1 << modifiers.indexOf(name));
        const key = bind.key.toLowerCase();
        const bare = key === "" || /^(super|shift|control|alt)_[lr]$/.test(key);
        return {
            text: bind.description,
            group: held.join(" + ") || Lang.tr("Alone"),
            caps: bare ? held : [...held, nameOf(bind.key)],
            lit: [...held.map(name => name.toLowerCase()), ...(bare ? [] : [key])]
        };
    }

    function nameOf(key) {
        const usual = usualNames[key.toLowerCase()];
        return usual ?? key.charAt(0).toUpperCase() + key.slice(1).toLowerCase();
    }

    function distinct(shortcuts) {
        const seen = new Set();
        return shortcuts.filter(shortcut => {
            const mark = shortcut.lit.join() + shortcut.text;
            return !seen.has(mark) && seen.add(mark);
        });
    }

    function found(sought, group) {
        const words = sought.toLowerCase().split(/\s+/).filter(word => word !== "");
        return all.filter(shortcut => {
            const haystack = [shortcut.text, ...shortcut.caps].join(" ").toLowerCase();
            return (group === "" || shortcut.group === group) && words.every(word => haystack.includes(word));
        });
    }
}
