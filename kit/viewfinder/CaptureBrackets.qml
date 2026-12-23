import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property size size
    required property bool taken
    readonly property int grain: 4
    readonly property int reach: Math.max(grain * 3, Math.min(56, size.width / 3, size.height / 3))

    Rectangle {
        anchors.fill: parent
        anchors.margins: -1
        color: "transparent"
        border.width: 1
        border.color: Qt.alpha(Style.skin.glow, root.taken ? 0.9 : 0.35)
    }
    Reticle {
        anchors.fill: parent
        anchors.margins: -root.grain * 3
        reach: root.reach + root.grain
        thickness: root.grain * 3
        color: Style.barGround
    }
    Reticle {
        anchors.fill: parent
        anchors.margins: -root.grain * 2
        reach: root.reach - root.grain
        thickness: root.grain
    }
}
