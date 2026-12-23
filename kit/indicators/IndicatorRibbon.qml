import QtQuick
import qs.modules.kit.core

Rectangle {
    id: root
    required property Indicator source

    implicitWidth: 380
    implicitHeight: 44
    color: Style.barGround

    Rectangle {
        width: root.source.silent ? 0 : parent.width * root.source.shown
        height: parent.height
        color: Qt.alpha(root.source.tone, 0.24)

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 3
            color: root.source.tone
        }
    }
    KitIcon {
        id: mark
        x: 16
        anchors.verticalCenter: parent.verticalCenter
        name: root.source.icon
        iconSize: 20
        lively: false
        color: Style.skin.ink
    }
    KitLabel {
        anchors.left: mark.right
        anchors.leftMargin: 12
        anchors.right: figure.left
        anchors.verticalCenter: parent.verticalCenter
        elide: Text.ElideRight
        font.pixelSize: 14
        font.weight: Font.DemiBold
        color: Style.skin.ink
        text: root.source.name
    }
    PixelText {
        id: figure
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        pixelSize: 2
        color: root.source.tone
        text: root.source.figure
    }
}
