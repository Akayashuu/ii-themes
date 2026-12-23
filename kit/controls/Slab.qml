import QtQuick
import qs.modules.kit.core

Item {
    id: root
    property color color: Style.barGround
    property bool pressed: false
    property bool raised: true
    property real rounding: Style.skin.radius || Style.radius
    readonly property int notch: Style.pixelated && Style.skin.radius < 4 ? 3 : 0
    readonly property color shade: Qt.darker(color, 1.45)

    Rectangle {
        visible: root.notch === 0
        anchors.fill: parent
        radius: Math.min(root.rounding, root.height / 2)
        color: root.color
    }

    Item {
        visible: root.notch > 0
        anchors.fill: parent

        Rectangle {
            x: root.notch
            width: parent.width - root.notch * 2
            height: root.notch
            color: root.pressed && root.raised ? root.shade : root.color
        }
        Rectangle {
            y: root.notch
            width: parent.width
            height: parent.height - root.notch * 2
            color: root.color
        }
        Rectangle {
            x: root.notch
            y: parent.height - height
            width: parent.width - root.notch * 2
            height: root.notch
            color: root.raised && !root.pressed ? root.shade : root.color
        }
    }
}
