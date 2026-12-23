import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property Indicator source

    implicitWidth: 310
    implicitHeight: panel.implicitHeight + 20

    Plate {
        id: panel
        x: 10
        y: 10
        width: parent.width - 20

        KitScene {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 270
            height: 78
            module: "indicators"
            vitals: root.source.vitals
        }

        Item {
            width: parent.width
            height: 26

            KitIcon {
                id: mark
                anchors.verticalCenter: parent.verticalCenter
                name: root.source.icon
                iconSize: 22
                lively: false
                color: root.source.silent ? Style.skin.dim : Style.skin.glow
            }
            KitLabel {
                anchors.left: mark.right
                anchors.leftMargin: 10
                anchors.right: figure.left
                anchors.verticalCenter: parent.verticalCenter
                elide: Text.ElideRight
                font.pixelSize: 14
                font.weight: Font.Bold
                color: Style.skin.ink
                text: root.source.name
            }
            PixelText {
                id: figure
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                pixelSize: 3
                color: root.source.tone
                text: root.source.figure
            }
        }

        Meter {
            width: parent.width
            ink: root.source.vitals.stormy ? Style.skin.alarm : Style.skin.glow
            ratio: root.source.silent ? 0 : root.source.shown
        }
    }
}
