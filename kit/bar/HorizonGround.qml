import QtQuick
import qs.modules.kit.core
import qs.modules.kit.wallpaper

Item {
    id: root
    required property list<var> clusters
    required property int aisle

    ShaderEffect {
        readonly property vector2d extent: Qt.vector2d(width, height)
        readonly property real side: Style.edge
        readonly property real grain: Style.pixelated ? 2 : 1
        readonly property color ground: Style.barGround
        anchors.fill: parent
        fragmentShader: Qt.resolvedUrl("../shaders/melt.frag.qsb")
    }
    Loader {
        anchors.fill: parent
        sourceComponent: Style.vertical ? meadow : ribbon

        Component {
            id: meadow
            BarScenery {
                id: scenery
                property var vitals
                clusters: root.clusters
                aisle: root.aisle
                layer.enabled: true
                layer.effect: ShaderEffect {
                    readonly property vector2d extent: Qt.vector2d(width, height)
                    readonly property real side: Style.edge
                    readonly property real grain: Style.pixelated ? 2 : 1
                    readonly property real veil: Style.vertical ? 0.6 : 0
                    readonly property vector4d glades: {
                        const [upper, lower] = scenery.windows;
                        return Qt.vector4d(upper.y, upper.y + upper.height, lower.y, lower.y + lower.height);
                    }
                    fragmentShader: Qt.resolvedUrl("../shaders/clearing.frag.qsb")
                }
            }
        }
        Component {
            id: ribbon
            Slot {
                name: "bar.horizon"
                given: ({ vitals: Climate.vitals, clusters: root.clusters })
                fallback: meadow
            }
        }
    }
}
