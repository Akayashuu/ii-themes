pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root
    readonly property bool active: Settings.values.theme === "random"
    readonly property var rules: Settings.values.random
    readonly property bool steady: rules.every === "hour" || rules.every === "day"
    readonly property string activeRules: active ? JSON.stringify(rules) : ""
    readonly property bool watched: Popups.any
    property string drawn: ""

    onActiveRulesChanged: refresh()
    onWatchedChanged: {
        if (watched)
            nextDraw.stop();
        else if (active)
            nextDraw.restart();
    }
    Component.onCompleted: refresh()

    function candidates() {
        const wished = rules.themes.filter(name => Themes.load(name) !== null);
        return wished.length > 0 ? wished : Themes.names;
    }

    function luck() {
        if (!steady)
            return Math.random();
        const stamp = Qt.formatDateTime(new Date(), rules.every === "day" ? "yyyyMMdd" : "yyyyMMddhh");
        const wave = Math.sin(Number(stamp) % 99991 * 12.9898) * 43758.5453;
        return wave - Math.floor(wave);
    }

    function refresh() {
        if (active && !watched)
            draw();
    }

    function draw() {
        const pool = candidates().filter(name => steady || name !== drawn);
        const chance = luck();
        while (pool.length > 0) {
            const [picked] = pool.splice(Math.floor(chance * pool.length), 1);
            if (rules.themes.includes(picked) || Themes.isAnimated(picked)) {
                drawn = picked;
                return;
            }
        }
    }

    SystemClock {
        enabled: root.active && root.steady
        precision: SystemClock.Hours
        onHoursChanged: root.refresh()
    }

    Timer {
        id: nextDraw
        interval: 700
        onTriggered: root.draw()
    }
}
