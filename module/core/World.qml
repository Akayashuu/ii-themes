import QtQuick

Item {
    id: root
    required property var vitals
    property var relief: [vitals.level]
    property int stations: 1
    property var sleepers: []
    property string module: "machines"
    property string subject: module
    property bool vista: false
    property real horizon: module === "promethee" ? 178 : 147
    property real swing: module === "promethee" ? 48 : 102
    readonly property bool awake: vitals.awake
    readonly property bool asleep: vitals.asleep
    readonly property bool stormy: vitals.stormy
    readonly property color tint: asleep ? Style.muted : stormy ? Style.alert : Style.accent
    readonly property real pace: asleep ? 0 : 0.35 + vitals.agitation * 1.8
    readonly property string outline: `${width}:${height}:${relief.map(height => Math.round(height * 50)).join()}`
    property int beat: 0
    property real travel: 0

    clip: true

    function wrap(value, span) {
        return ((value % span) + span) % span;
    }

    function bounce(value, span) {
        return span - Math.abs(wrap(value, span * 2) - span);
    }

    function snap(value, unit = 3) {
        return Math.round(value / unit) * unit;
    }

    function crossing(distance, breadth) {
        return wrap(distance, width + breadth) - breadth;
    }

    function levelAt(x) {
        const last = relief.length - 1;
        if (last < 1)
            return relief[0] ?? 0;
        const place = Math.max(0, Math.min(last, x / Math.max(1, width) * relief.length - 0.5));
        const from = Math.min(last - 1, Math.floor(place));
        const part = place - from;
        return relief[from] + (relief[from + 1] - relief[from]) * part * part * (3 - 2 * part);
    }

    function surfaceAt(x) {
        return horizon + (0.5 - levelAt(x)) * swing;
    }

    Timer {
        running: root.visible && Style.animated
        repeat: true
        interval: 90
        onTriggered: {
            root.beat++;
            root.travel += root.pace;
        }
    }
}
