pragma Singleton

import QtQuick
import Quickshell
import qs.modules.kit.core

Singleton {
    id: root
    readonly property var values: Settings.values
    readonly property var drawn: values.random.themes
    readonly property bool wholeDraw: drawn.length === 0
    readonly property string scope: wholeDraw ? Lang.tr("all the themes") : Lang.many(drawn.length, "a single theme", "%1 themes")

    function step(way) {
        const names = Themes.names;
        Settings.save({ theme: names[(names.indexOf(Style.name) + way + names.length) % names.length] });
    }

    function shuffle(on) {
        Settings.save({ theme: on ? "random" : Style.name });
    }

    function toggleDraw(name) {
        const pool = wholeDraw ? Themes.names : drawn;
        const next = pool.includes(name) ? pool.filter(other => other !== name) : [...pool, name];
        if (next.length > 0)
            Settings.save({ random: { themes: next.length === Themes.names.length ? [] : next } });
    }
}
