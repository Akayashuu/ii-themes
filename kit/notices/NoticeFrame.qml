import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property string form
    required property bool hot
    required property int place
    required property real ratio
    required property bool timed
    required property string title
    required property string aside
    readonly property color ink: hot ? Style.skin.alarm : Style.skin.glow

    Loader {
        anchors.fill: parent
        sourceComponent: ({ capsule: cartridge, strip: ribbon })[root.form] ?? plate
    }

    Component {
        id: plate
        Item {
            Rectangle {
                anchors.fill: parent
                visible: root.form === "islands"
                radius: Style.skin.radius
                color: Style.barGround
            }
            Plate {
                anchors.fill: parent
                place: root.place
                hot: root.hot
            }
        }
    }
    Component {
        id: cartridge
        Bezel {
            Rectangle {
                x: 6
                y: 6
                width: parent.width - 12
                height: 24
                radius: parent.notch ? 0 : 14
                color: root.ink

                KitLabel {
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.right: when.left
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    font.weight: Font.Bold
                    color: Style.skin.facing(root.ink)
                    text: root.title
                }
                KitLabel {
                    id: when
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    color: Style.skin.facing(root.ink)
                    text: root.aside
                }
            }
        }
    }
    Component {
        id: ribbon
        Rectangle {
            color: Style.barGround

            Rectangle {
                width: 4
                height: parent.height
                color: Qt.alpha(root.ink, 0.28)
            }
            Rectangle {
                y: parent.height - height
                width: 4
                height: parent.height * (root.timed ? root.ratio : 1)
                color: root.ink
            }
        }
    }
}
