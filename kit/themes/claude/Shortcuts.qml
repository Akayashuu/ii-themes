import QtQuick
import qs.modules.kit.core

Item {
    property string hint
    property string action
    width: parent.width
    height: 15
    KitLabel {
        font.pixelSize: 11
        color: Style.muted
        text: hint
    }
    KitLabel {
        anchors.right: parent.right
        font.pixelSize: 11
        color: Style.accent
        text: action
    }
}
