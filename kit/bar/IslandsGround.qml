import QtQuick
import Qt5Compat.GraphicalEffects
import qs.modules.kit.core

Item {
    id: root
    required property list<var> clusters
    readonly property int margin: Style.vertical ? 5 : 10
    readonly property int channel: 4
    readonly property var plates: clusters.map(({ from, to }) => ({ from: from - margin, to: to + margin }))
    readonly property var windows: [0, 1].map(index => ({ from: plates[index].to + channel, to: plates[index + 1].from - channel }))

    Item {
        anchors.fill: parent
        layer.enabled: true
        layer.effect: OpacityMask {
            maskSource: Item {
                width: root.width
                height: root.height

                Repeater {
                    model: root.windows
                    delegate: BarTile {
                        required property var modelData
                        from: modelData.from
                        to: modelData.to
                    }
                }
            }
        }

        Rectangle {
            anchors.fill: parent
            color: Style.barGround
        }
        BarScenery {
            anchors.fill: parent
            clusters: root.clusters
            aisle: root.margin + root.channel
        }
    }
    Repeater {
        model: root.plates
        delegate: BarTile {
            required property var modelData
            from: modelData.from
            to: modelData.to
            color: Style.barGround
            border.width: Style.skin.border
            border.color: Style.skin.edge
        }
    }
}
