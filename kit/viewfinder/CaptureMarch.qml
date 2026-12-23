import QtQuick
import QtQuick.Shapes
import qs.modules.kit.core

Item {
    id: root
    required property size size
    required property bool taken
    readonly property int grain: 3
    readonly property int reach: Math.max(grain * 2, Math.min(30, size.width / 3, size.height / 3))

    Shape {
        anchors.fill: parent
        anchors.margins: -root.grain / 2

        ShapePath {
            id: edge
            strokeColor: Qt.alpha(Style.skin.glow, root.taken ? 0.9 : 0.6)
            strokeWidth: root.grain
            strokeStyle: ShapePath.DashLine
            dashPattern: [2, 2]
            capStyle: ShapePath.FlatCap
            joinStyle: ShapePath.MiterJoin
            fillColor: "transparent"

            PathRectangle {
                width: root.width + root.grain
                height: root.height + root.grain
            }
        }

        NumberAnimation {
            target: edge
            property: "dashOffset"
            running: root.visible && !root.taken && Style.animated
            loops: Animation.Infinite
            from: 4
            to: 0
            duration: 480
        }
    }

    Reticle {
        anchors.fill: parent
        anchors.margins: -root.grain * 2
        reach: root.reach
        thickness: root.grain * 2
    }
}
