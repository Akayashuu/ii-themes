import QtQuick
import qs.modules.kit.core

Row {
    id: root
    required property real strength
    property color ink: Style.skin.ink
    spacing: 2

    Repeater {
        model: 4
        delegate: Rectangle {
            required property int index
            anchors.bottom: parent.bottom
            width: 4
            height: 4 + index * 4
            radius: Style.pixelated ? 0 : 1
            color: Qt.alpha(root.ink, root.strength > index * 25 ? 1 : 0.22)
        }
    }
}
