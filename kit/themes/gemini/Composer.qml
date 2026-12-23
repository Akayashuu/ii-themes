import QtQuick
import qs.modules.kit.core

Rectangle {
    id: composer
    property string hint: ""
    property string action: ""
    property bool dull: false
    width: parent.width
    height: 44
    radius: 22
    color: Style.skin.plate
    border.width: 1
    border.color: Style.skin.edge

    KitLabel {
        x: 18
        anchors.verticalCenter: parent.verticalCenter
        font.pixelSize: 12
        color: Style.skin.dim
        text: composer.hint
    }
    KitLabel {
        anchors.right: seal.left
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        font.pixelSize: 12
        font.weight: Font.DemiBold
        color: Style.skin.glow
        text: composer.action
    }
    Rectangle {
        id: seal
        anchors.right: parent.right
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        width: 32
        height: 32
        radius: 16
        color: "#2a3355"

        Star {
            anchors.centerIn: parent
            width: 20
            inks: composer.dull ? Style.theme.ashes : Style.theme.spectrum
        }
    }
}
