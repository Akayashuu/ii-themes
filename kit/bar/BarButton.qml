import QtQuick
import qs.modules.common.widgets
import qs.modules.kit.core

MouseArea {
    id: root
    property string icon: ""
    property string text: ""
    property color ink: Style.skin.ink
    property int iconSize: 20

    implicitHeight: 28
    hoverEnabled: true

    Rectangle {
        anchors.fill: parent
        radius: Style.pixelated ? Math.min(6, Style.skin.radius) : 10
        color: Qt.alpha(Style.skin.ink, root.pressed ? 0.24 : root.containsMouse ? 0.14 : 0)
    }
    Row {
        anchors.centerIn: parent
        spacing: 3

        MaterialSymbol {
            anchors.verticalCenter: parent.verticalCenter
            iconSize: root.iconSize
            fill: 1
            color: root.ink
            text: root.icon
        }
        BarLabel {
            anchors.verticalCenter: parent.verticalCenter
            visible: text !== ""
            color: root.ink
            text: root.text
        }
    }
}
