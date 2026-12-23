pragma Singleton

import QtQuick
import Quickshell

Singleton {
    readonly property var declared: Object.entries(Modules.surfaces).map(([name, surface]) => ({ name, title: surface.title }))

    function lookOf(name) {
        const chosen = Settings.values.surfaces ?? {};
        return chosen[name] ?? chosen[Modules.surfaces[name]?.follows] ?? "theme";
    }

    function themed(name) {
        return lookOf(name) !== "ii";
    }

    function choose(name, look) {
        Settings.save({ surfaces: { [name]: look } });
    }
}
