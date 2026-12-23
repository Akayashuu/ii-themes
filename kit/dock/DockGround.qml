import QtQuick
import qs.modules.common
import qs.modules.kit.core
import qs.modules.kit.wallpaper

Item {
    id: root
    required property real inset
    required property real screen
    required property list<var> berths

    Loader {
        anchors.fill: parent
        sourceComponent: ({ islands, capsule, strip })[Style.panelForm] ?? horizon
    }

    component Landscape: Strand {
        grain: 3
        footing: 14
        vitals: Climate.vitals
    }

    Component {
        id: horizon
        Item {
            Landscape {
                id: shore
                readonly property int flank: 110
                x: root.inset - flank
                width: parent.width - x * 2
                height: parent.height
                layer.enabled: true
                layer.effect: ShaderEffect {
                    readonly property vector2d extent: Qt.vector2d(width, height)
                    readonly property real flank: shore.flank
                    readonly property real grain: Style.pixelated ? 3 : 1
                    readonly property real veil: 0.84
                    readonly property color ground: Style.barGround
                    fragmentShader: Qt.resolvedUrl("../shaders/shore.frag.qsb")
                }
            }
        }
    }
    Component {
        id: islands
        Item {
            Repeater {
                model: root.berths
                delegate: Rectangle {
                    required property var modelData
                    x: modelData.from
                    width: modelData.to - modelData.from
                    height: parent.height
                    radius: Math.min(height / 2, Style.skin.radius * 1.5)
                    color: Style.barGround
                    border.width: Math.max(1, Style.skin.border)
                    border.color: Style.skin.edge
                }
            }
        }
    }
    Component {
        id: capsule
        Item {
            Bezel {
                x: root.inset
                width: parent.width - x * 2
                height: parent.height
            }
            Landscape {
                id: glass
                x: root.inset + 10
                y: 10
                width: root.screen
                height: parent.height - y * 2
            }
            Rectangle {
                anchors.fill: glass
                color: "transparent"
                border.width: Style.pixelated ? 3 : 1
                border.color: Style.skin.edge
            }
            Repeater {
                model: root.berths.slice(1)
                delegate: Rectangle {
                    required property var modelData
                    x: modelData.from
                    y: 14
                    width: Style.pixelated ? 3 : 1
                    height: parent.height - y * 2
                    color: Style.skin.edge
                }
            }
        }
    }
    Component {
        id: strip
        Rectangle {
            color: Style.barGround

            Rectangle {
                width: parent.width
                height: 3
                color: Qt.alpha(Style.skin.glow, 0.28)
            }
            Rectangle {
                x: root.inset
                width: parent.width - x * 2
                height: 3
                color: Style.skin.glow
            }
        }
    }
}
