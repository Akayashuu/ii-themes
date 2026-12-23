import QtQuick
import qs.modules.kit.core

Row {
    id: root
    required property string icon
    required property string text
    property color tone: Style.skin.ink
    visible: text !== ""
    spacing: 7

    KitIcon {
        anchors.verticalCenter: parent.verticalCenter
        name: root.icon
        iconSize: 18
        lively: false
        color: Style.skin.dim
    }
    KitLabel {
        anchors.verticalCenter: parent.verticalCenter
        color: root.tone
        text: root.text
    }
}
