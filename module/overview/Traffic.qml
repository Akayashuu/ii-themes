import QtQuick
import qs.modules.kit.core

Item {
    id: root
    property var cars: []
    property var neon: ["#ff5fa2"]
    property var lanes: []
    property bool grounded: false
    readonly property int perLane: 4

    Repeater {
        model: root.cars.length ? root.lanes.length * root.perLane : 0
        delegate: PixelSprite {
            id: car
            required property int index
            readonly property int lane: Math.floor(index / root.perLane)
            readonly property bool homeward: lane % 2 === 1
            readonly property real pace: 0.7 + index * 7 % 5 * 0.12
            readonly property real lap: (index * 0.618 + clock.lap * pace) % 1
            frames: root.cars
            pixelSize: 4
            interval: 180
            mirrored: homeward
            color: root.neon[index * 5 % root.neon.length]
            highlight: "#fff3c4"
            inks: ({ "w": "#bfefff", "k": "#0b0a12", "e": "#0b0a12", "y": "#ffe27a", "r": "#ff5a5a" })
            opacity: root.grounded ? 1 : 0.75
            x: Math.round(((homeward ? 1 - lap : lap) * (root.width + 200) - 100) / 4) * 4
            y: Math.round((root.lanes[lane] - height + (root.grounded ? 0 : Math.sin(clock.lap * 40 + index) * 6)) / 4) * 4
        }
    }

    Timer {
        id: clock
        property real lap: 0
        running: root.visible && Style.animated
        repeat: true
        interval: 50
        onTriggered: lap += 0.0035
    }
}
