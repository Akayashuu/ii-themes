import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property real ratio
    property color ink: Style.skin.glow
    readonly property int cells: Math.max(1, Math.floor((width + 2) / 6))
    readonly property real share: Math.max(0, Math.min(1, ratio))
    implicitHeight: 6

    Row {
        visible: Style.pixelated
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 2

        Repeater {
            model: root.cells
            delegate: Rectangle {
                required property int index
                width: 4
                height: 6
                color: index < Math.ceil(root.share * root.cells) ? root.ink : Qt.alpha(Style.skin.ink, 0.2)
            }
        }
    }
    Rectangle {
        visible: !Style.pixelated
        width: parent.width
        height: 5
        radius: 2.5
        color: Qt.alpha(Style.skin.ink, 0.18)

        Rectangle {
            width: Math.round(parent.width * root.share)
            height: parent.height
            radius: parent.radius
            color: root.ink
        }
    }
}
