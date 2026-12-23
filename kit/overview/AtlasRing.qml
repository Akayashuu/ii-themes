import QtQuick
import qs.modules.kit.core

Item {
    id: root
    readonly property int reach: 24
    property int beat: 0
    readonly property int breath: Style.animated && beat % 10 < 5 ? 3 : 0

    Timer {
        running: root.visible && Style.animated
        repeat: true
        interval: 90
        onTriggered: root.beat++
    }

    Rectangle {
        anchors.fill: parent
        color: "transparent"
        border.width: 3
        border.color: Style.skin.glow
    }

    Repeater {
        model: 4
        delegate: Item {
            id: corner
            required property int index
            readonly property bool far: index % 2 === 1
            readonly property bool low: index > 1
            x: far ? root.width - width + 3 + root.breath : -3 - root.breath
            y: low ? root.height - height + 3 + root.breath : -3 - root.breath
            width: root.reach
            height: root.reach

            Rectangle {
                y: corner.low ? parent.height - height : 0
                width: parent.width
                height: 6
                color: Style.skin.glow
            }
            Rectangle {
                x: corner.far ? parent.width - width : 0
                width: 6
                height: parent.height
                color: Style.skin.glow
            }
        }
    }
}
