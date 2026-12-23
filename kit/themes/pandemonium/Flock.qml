import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property var world
    required property var frames
    required property var inks
    property int count: 3
    property int grain: 2
    property real ceiling: 0
    property real depth: height * 0.4

    Repeater {
        model: root.count
        delegate: PixelSprite {
            required property int index
            readonly property real path: root.world.crossing(root.world.beat * (1.1 + index * 0.35) + index * root.width * 0.31, 60)
            readonly property bool leftward: index % 2 === 1
            pixelSize: root.grain
            interval: 200 + index * 30
            mirrored: leftward
            frames: root.frames
            inks: root.inks
            x: root.world.snap(leftward ? root.width - path - width : path, root.grain)
            y: root.world.snap(root.ceiling + root.depth * (index + 0.5) / root.count + 14 * Math.sin(root.world.beat * 0.06 + index * 2), root.grain)
        }
    }
}
