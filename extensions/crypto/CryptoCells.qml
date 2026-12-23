import QtQuick
import qs.modules.kit.core

Row {
    id: root
    required property var labels
    property var tones: []

    Repeater {
        model: root.labels
        delegate: KitLabel {
            required property string modelData
            required property int index
            width: 52
            horizontalAlignment: Text.AlignRight
            font.pixelSize: 11
            color: root.tones[index] ?? Style.muted
            text: modelData
        }
    }
}
