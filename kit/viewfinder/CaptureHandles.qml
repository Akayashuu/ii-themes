import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property size size
    required property bool taken
    readonly property int bead: 14

    Rectangle {
        anchors.fill: parent
        anchors.margins: -2
        radius: Math.min(Style.skin.radius, root.size.width / 2, root.size.height / 2)
        color: "transparent"
        border.width: 2
        border.color: Qt.alpha(Style.skin.glow, root.taken ? 1 : 0.8)
    }
    Repeater {
        model: [[0, 0], [0.5, 0], [1, 0], [0, 0.5], [1, 0.5], [0, 1], [0.5, 1], [1, 1]]
        delegate: Rectangle {
            required property var modelData
            visible: !root.taken && root.size.width > root.bead * 4 && root.size.height > root.bead * 4
            x: Math.round(root.width * modelData[0] - width / 2)
            y: Math.round(root.height * modelData[1] - height / 2)
            width: root.bead
            height: root.bead
            radius: root.bead / 2
            color: Style.barGround
            border.width: 3
            border.color: Style.skin.glow
        }
    }
}
