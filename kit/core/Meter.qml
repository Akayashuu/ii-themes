import QtQuick

Slot {
    id: root
    required property real ratio
    property color ink: Style.skin.glow

    implicitHeight: 9
    name: "kit.meter"
    given: ({ ratio: Math.max(0, Math.min(1, ratio)), ink })
    fallback: Component {
        Row {
            id: cells
            required property real ratio
            required property color ink
            readonly property int count: Math.max(1, Math.floor((width + 2) / 8))
            spacing: 2

            Repeater {
                model: cells.count
                delegate: Rectangle {
                    required property int index
                    width: 6
                    height: 9
                    color: index < Math.round(cells.ratio * cells.count) || index === 0 && cells.ratio > 0 ? cells.ink : Qt.alpha(cells.ink, 0.2)
                }
            }
        }
    }
}
