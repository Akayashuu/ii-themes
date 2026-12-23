import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property KeyboardStage stage

    Loader {
        anchors.fill: parent
        sourceComponent: ({ islands, capsule, strip })[root.stage.form] ?? horizon
    }

    component Tools: KeyboardTools {
        stage: root.stage
    }

    Component {
        id: horizon
        Cabin {
            berth: root.stage.hem.left - margin
            title: root.stage.title
            vitals: root.stage.vitals
            desk: Tools {
                columns: 2
            }
        }
    }
    Component {
        id: islands
        Item {
            component Island: Rectangle {
                radius: Style.skin.radius
                color: Style.barGround
                border.width: Math.max(1, Style.skin.border)
                border.color: Style.skin.edge
            }

            Island {
                y: (parent.height - height) / 2
                width: column.implicitWidth + 24
                height: column.implicitHeight + 28

                Tools {
                    id: column
                    anchors.centerIn: parent
                    columns: 1
                }
            }
            Island {
                x: root.stage.hem.left - root.stage.hem.right
                width: parent.width - x
                height: parent.height
            }
        }
    }
    Component {
        id: capsule
        Bezel {
            Strand {
                id: glass
                x: root.stage.hem.right
                y: x
                width: parent.width - x * 2 - tools.width - 12
                height: root.stage.hem.top - y - 12
                grain: 3
                footing: 14
                vitals: root.stage.vitals

                PixelText {
                    x: 14
                    anchors.verticalCenter: parent.verticalCenter
                    pixelSize: 3
                    text: root.stage.title
                    color: Style.skin.sky
                    shade: Style.skin.skyShade
                }
            }
            Rectangle {
                anchors.fill: glass
                color: "transparent"
                border.width: Style.pixelated ? 3 : 1
                border.color: Style.skin.edge
            }
            Tools {
                id: tools
                anchors.right: parent.right
                anchors.rightMargin: root.stage.hem.right
                anchors.verticalCenter: glass.verticalCenter
                columns: 2
            }
        }
    }
    Component {
        id: strip
        Rectangle {
            color: Style.barGround

            Rectangle {
                width: parent.width
                height: 4
                color: Style.skin.glow
            }
            Tools {
                anchors.right: parent.right
                anchors.rightMargin: 20
                y: 22
                columns: 1
            }
        }
    }
}
