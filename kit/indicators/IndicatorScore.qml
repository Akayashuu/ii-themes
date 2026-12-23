import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property Indicator source
    readonly property int steps: 16

    implicitWidth: 300
    implicitHeight: 128

    Bezel {
        x: 10
        y: 10
        width: parent.width - 20
        height: parent.height - 20

        KitIcon {
            x: 18
            y: 18
            name: root.source.icon
            iconSize: 24
            grain: 3
            lively: false
            color: root.source.silent ? Style.skin.dim : Style.skin.ink
        }
        KitLabel {
            x: 18
            y: 50
            width: figure.x - x - 8
            elide: Text.ElideRight
            font.weight: Font.Bold
            color: Style.skin.dim
            text: root.source.name
        }
        PixelText {
            id: figure
            anchors.right: parent.right
            anchors.rightMargin: 18
            y: 18
            pixelSize: 6
            color: root.source.tone
            text: root.source.figure.padStart(3, "0")
        }
        Row {
            id: cells
            readonly property real cell: (parent.width - 36 - spacing * (root.steps - 1)) / root.steps
            x: 18
            y: 78
            spacing: 4

            Repeater {
                model: root.steps
                delegate: Rectangle {
                    required property int index
                    readonly property bool reached: !root.source.silent && index < Math.ceil(root.source.shown * root.steps)
                    width: cells.cell
                    height: 14
                    radius: Style.pixelated ? 0 : 3
                    color: reached ? root.source.tone : Qt.alpha(Style.skin.ink, 0.12)
                }
            }
        }
    }
}
