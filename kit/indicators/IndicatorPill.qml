import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property Indicator source

    implicitWidth: 320
    implicitHeight: 68

    Rectangle {
        x: 10
        y: 10
        width: parent.width - 20
        height: parent.height - 20
        radius: Math.min(height / 2, Style.skin.radius * 2)
        color: Style.barGround
        border.width: Math.max(1, Style.skin.border)
        border.color: Style.skin.edge

        KitIcon {
            id: mark
            x: 16
            anchors.verticalCenter: parent.verticalCenter
            name: root.source.icon
            iconSize: 22
            lively: false
            color: root.source.silent ? Style.skin.dim : Style.skin.glow
        }
        Meter {
            anchors.left: mark.right
            anchors.leftMargin: 12
            anchors.right: figure.left
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            ink: root.source.vitals.stormy ? Style.skin.alarm : Style.skin.glow
            ratio: root.source.silent ? 0 : root.source.shown
        }
        KitLabel {
            id: figure
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            width: 30
            horizontalAlignment: Text.AlignRight
            font.pixelSize: 15
            font.weight: Font.Bold
            color: root.source.vitals.stormy ? Style.skin.alarm : Style.skin.ink
            text: root.source.figure
        }
    }
}
