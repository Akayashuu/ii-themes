import QtQuick
import qs.modules.kit.core

Column {
    id: entry
    property string state: "  OK  "
    property color light: "#5fe06f"
    property string message
    property real ratio: -1
    property string value
    property color ink: Style.neutral
    width: parent.width
    spacing: 2
    Row {
        Log {
            text: "["
        }
        Log {
            font.weight: Font.Bold
            color: entry.light
            text: entry.state
        }
        Log {
            width: entry.width - x
            elide: Text.ElideRight
            text: `] ${entry.message}`
        }
    }
    Log {
        visible: entry.ratio >= 0
        color: entry.ink
        text: `         ${"█".repeat(Math.round(Math.max(0, Math.min(1, entry.ratio)) * 14)).padEnd(14, "░")} ${entry.value}`
    }
}
