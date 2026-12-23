import QtQuick
import qs.modules.kit.core

Row {
    id: blocks
    required property real ratio
    property color ink: Style.theme.pen
    readonly property int count: Math.max(1, Math.floor((width + 2) / 10))
    height: 8
    spacing: 2

    Repeater {
        model: blocks.count
        delegate: Rectangle {
            required property int index
            width: 8
            height: 8
            color: index + 0.5 < blocks.ratio * blocks.count || index === 0 && blocks.ratio > 0 ? blocks.ink : Qt.alpha(blocks.ink, 0.13)
        }
    }
}
