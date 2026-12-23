import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property var world
    required property var frames
    required property var inks
    required property color chain
    property int count: 5
    property int grain: 2
    property real stride: frames[0][0].length * grain + 18
    property real speed: 0.8
    readonly property real length: count * stride
    readonly property real head: world.crossing(world.travel * speed + world.width * 0.55, length)

    Repeater {
        model: root.count
        delegate: Item {
            id: soul
            required property int index
            readonly property real path: root.head + index * root.stride
            x: root.world.snap(path, root.grain)
            y: root.world.snap(root.world.surfaceAt(path + walker.width / 2) + root.grain * 2, root.grain) - walker.height

            PixelSprite {
                id: walker
                pixelSize: root.grain
                interval: 360
                frames: root.frames
                inks: root.inks
            }
            Repeater {
                model: soul.index < root.count - 1 ? 5 : 0
                delegate: Rectangle {
                    required property int index
                    x: walker.width + index * (root.stride - walker.width) / 5
                    y: root.world.snap(walker.height * 0.55 + 4 * Math.sin((index + 1) / 6 * Math.PI), root.grain)
                    width: root.grain
                    height: root.grain
                    color: root.chain
                }
            }
        }
    }
}
