import QtQuick

Row {
    id: root
    required property real ratio
    required property color fillColor
    readonly property int cells: Math.max(1, Math.floor(width / glyph.advanceWidth) - 2)
    readonly property int filled: Math.round(Math.max(0, Math.min(1, shownRatio)) * cells)
    readonly property real stretch: Math.max(0, (width - (cells + 2) * glyph.advanceWidth) / (cells + 2))
    property real shownRatio: ratio

    Behavior on shownRatio {
        NumberAnimation { duration: 350; easing.type: Easing.OutCubic }
    }

    TextMetrics {
        id: glyph
        font.family: MachineSettings.family
        font.pixelSize: 11
        text: "■"
    }

    component Segment: MachineLabel {
        height: root.height
        verticalAlignment: Text.AlignVCenter
        font.pixelSize: 11
        font.letterSpacing: root.stretch
    }

    Segment {
        color: MachineSettings.muted
        text: "["
    }
    Segment {
        color: root.fillColor
        text: "■".repeat(root.filled)
    }
    Segment {
        color: MachineSettings.muted
        opacity: 0.6
        text: "·".repeat(root.cells - root.filled)
    }
    Segment {
        color: MachineSettings.muted
        text: "]"
    }
}
