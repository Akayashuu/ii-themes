import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property string verdict
    required property bool refused
    required property rect face
    readonly property color accent: refused ? Style.skin.alarm : Style.skin.glow

    Loader {
        anchors.fill: parent
        sourceComponent: ({ islands, capsule, strip })[Style.panelForm] ?? null
    }

    Component {
        id: islands
        Item {
            Rectangle {
                x: root.face.x
                y: root.face.y
                width: root.face.width
                height: root.face.height
                radius: Style.skin.radius
                color: Style.barGround
                border.width: Math.max(1, Style.skin.border)
                border.color: Style.skin.edge

                KitLabel {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 14
                    font.weight: Font.Bold
                    color: root.accent
                    text: root.verdict
                }
            }
        }
    }
    Component {
        id: capsule
        Bezel {
            id: cabinet

            Rectangle {
                x: 8
                y: 8
                width: parent.width - x * 2
                height: root.face.y - y * 2
                radius: cabinet.notch ? 0 : 14
                color: root.accent

                PixelText {
                    anchors.centerIn: parent
                    pixelSize: 3
                    color: Style.skin.facing(root.accent)
                    text: root.verdict
                }
            }
            Rectangle {
                x: root.face.x
                y: root.face.y
                width: root.face.width
                height: root.face.height
                color: Qt.tint(Style.barGround, Qt.alpha("#000000", 0.3))
                border.width: cabinet.notch || 1
                border.color: Style.skin.edge
            }
        }
    }
    Component {
        id: strip
        Rectangle {
            color: Style.barGround

            Rectangle {
                anchors.right: parent.right
                width: 4
                height: parent.height
                color: root.accent
            }
            KitLabel {
                x: root.face.x
                y: Math.round(root.face.y / 2)
                font.pixelSize: 15
                font.weight: Font.Bold
                color: root.accent
                text: root.verdict
            }
        }
    }
}
