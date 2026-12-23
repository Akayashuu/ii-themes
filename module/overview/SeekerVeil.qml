import QtQuick
import qs.modules.kit.core

Item {
    id: root
    property color color: Style.barGround
    readonly property int grain: 4
    readonly property var thresholds: [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

    Rectangle {
        width: root.width - fringe.width
        height: root.height
        color: root.color
    }

    Rectangle {
        id: fringe
        anchors.right: parent.right
        width: 140
        height: root.height
        visible: !Style.pixelated
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop {
                position: 0
                color: root.color
            }
            GradientStop {
                position: 1
                color: Qt.alpha(root.color, 0)
            }
        }
    }

    Canvas {
        readonly property var look: [root.color, width, height]
        anchors.fill: fringe
        visible: Style.pixelated
        antialiasing: false
        smooth: false
        onLookChanged: requestPaint()
        onPaint: {
            const context = getContext("2d");
            context.reset();
            context.fillStyle = root.color;
            const columns = Math.ceil(width / root.grain);
            for (let column = 0; column < columns; column++) {
                for (let row = 0; row * root.grain < height; row++) {
                    if (root.thresholds[row % 4 * 4 + column % 4] >= (column + 1) / columns * 16)
                        context.fillRect(column * root.grain, row * root.grain, root.grain, root.grain);
                }
            }
        }
    }
}
