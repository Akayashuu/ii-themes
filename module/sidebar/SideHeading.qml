import QtQuick
import qs.modules.kit.core

Item {
    id: root
    default property alias content: line.data
    property string text: ""

    width: parent?.width ?? 0
    implicitHeight: 30

    KitLabel {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - line.width - 8
        elide: Text.ElideRight
        font.weight: Font.Bold
        color: Style.skin.ink
        text: root.text
    }
    Row {
        id: line
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6
    }
}
