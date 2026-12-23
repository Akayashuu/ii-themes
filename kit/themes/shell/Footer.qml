import QtQuick
import qs.modules.kit.core

Item {
    id: footer
    property string hint
    property string action
    height: 18

    KitLabel {
        x: 4
        anchors.verticalCenter: parent.verticalCenter
        font.pixelSize: 12
        color: Style.muted
        text: footer.hint
    }
    KitLabel {
        anchors.right: parent.right
        anchors.rightMargin: 4
        anchors.verticalCenter: parent.verticalCenter
        font.pixelSize: 12
        font.weight: Font.Medium
        color: Style.accent
        text: footer.action
    }
}
