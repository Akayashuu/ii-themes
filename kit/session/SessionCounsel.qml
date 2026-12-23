import QtQuick
import qs.modules.kit.core

Column {
    id: root
    required property var departure
    property int alignment: Text.AlignHCenter
    spacing: 6

    component Line: KitLabel {
        width: parent?.width ?? 0
        horizontalAlignment: root.alignment
        wrapMode: Text.Wrap
        font.pixelSize: 14
    }

    Line {
        color: Style.skin.dim
        text: root.departure.leaving ? Lang.tr("Esc to stay") : Lang.tr("Arrows to choose, Enter to confirm, Esc to stay")
    }
    Repeater {
        model: root.departure.warnings
        delegate: Line {
            required property string modelData
            color: Style.skin.alarm
            text: modelData
        }
    }
}
