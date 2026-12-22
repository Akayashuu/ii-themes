import QtQuick

Item {
    id: root
    property real gap: 24
    property color pin: "#c9ccd2"
    readonly property int across: Math.floor((width - gap) / gap)
    readonly property int down: Math.floor((height - gap) / gap)
    readonly property int reach: Math.round(gap * 0.5)

    anchors.fill: parent

    Repeater {
        model: Math.max(0, root.across * 2)
        delegate: Rectangle {
            required property int index
            x: Math.round((root.width - root.across * root.gap) / 2 + (index % root.across + 0.5) * root.gap) - 4
            y: index < root.across ? -root.reach : root.height
            width: 8
            height: root.reach
            color: root.pin
        }
    }
    Repeater {
        model: Math.max(0, root.down * 2)
        delegate: Rectangle {
            required property int index
            x: index < root.down ? -root.reach : root.width
            y: Math.round((root.height - root.down * root.gap) / 2 + (index % root.down + 0.5) * root.gap) - 4
            width: root.reach
            height: 8
            color: root.pin
        }
    }
}
