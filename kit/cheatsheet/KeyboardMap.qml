import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.core

Item {
    id: root
    required property var keys
    required property size span
    required property var lit
    required property var known
    readonly property int unit: Math.floor(Math.min(width / span.width, height / span.height))
    readonly property int gap: 3

    Item {
        anchors.centerIn: parent
        width: root.span.width * root.unit
        height: root.span.height * root.unit

        Repeater {
            model: root.keys
            delegate: KeyCap {
                required property var modelData
                readonly property bool useful: modelData.names.some(name => root.known.includes(name))
                x: modelData.x * root.unit
                y: modelData.y * root.unit
                width: modelData.breadth * root.unit - root.gap
                height: root.unit - root.gap
                pressed: lit
                opacity: lit || useful ? 1 : 0.45
                lit: modelData.names.some(name => root.lit.includes(name))
                textSize: Math.max(9, Math.round(root.unit * 0.3))
                text: modelData.label
            }
        }
    }
}
