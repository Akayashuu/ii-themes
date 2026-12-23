import QtQuick
import qs.modules.kit.core

Rectangle {
    id: root
    required property var machine
    required property int place
    readonly property var vitals: machine.vitals
    readonly property bool online: machine.online
    readonly property bool asleep: vitals.asleep
    readonly property bool stormy: vitals.stormy
    readonly property var lead: machine.read(machine.gauges[0] ?? "ram")
    readonly property var others: machine.gauges.slice(1).map(metric => machine.read(metric))
    readonly property var disks: machine.disks
    readonly property var readings: [lead, ...others, ...disks]
    readonly property real pace: 0.35 + vitals.agitation * 1.8
    property int beat: 0
    property real travel: place * 37

    implicitWidth: 312
    implicitHeight: 372
    color: Style.panoramic ? "transparent" : Style.card
    clip: true

    function amount(reading) {
        return `${reading.headline.value} ${reading.headline.unit ?? ""}`.trim();
    }

    function share(reading) {
        return reading.headline.value === "--" ? "--" : Lang.percent(Math.round(reading.ratio * 100));
    }

    function tone(reading, calm) {
        return reading.warning ? Style.alert : calm;
    }

    function wrap(value, span) {
        return ((value % span) + span) % span;
    }

    function bounce(value, span) {
        return span - Math.abs(wrap(value, span * 2) - span);
    }

    Timer {
        running: root.visible && Style.animated
        repeat: true
        interval: 90
        onTriggered: {
            root.beat++;
            if (root.online)
                root.travel += root.pace;
        }
    }
}
