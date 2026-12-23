import QtQuick
import qs.modules.kit.core

Column {
    id: call
    property string tool
    property string argument
    property color light: Style.positive
    default property alias output: lines.data
    width: parent.width
    spacing: 3
    Row {
        spacing: 7
        KitLabel {
            color: call.light
            text: "●"
        }
        KitLabel {
            font.weight: Font.Bold
            text: call.tool
        }
        KitLabel {
            color: Style.neutral
            text: `(${call.argument})`
        }
    }
    Item {
        width: call.width
        height: lines.implicitHeight
        KitLabel {
            x: 15
            color: Style.muted
            text: "⎿"
        }
        Column {
            id: lines
            x: 32
            width: parent.width - 32
            spacing: 2
        }
    }
}
