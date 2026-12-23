import QtQuick

Item {
    id: root
    property real reach: 18
    property real thickness: 2
    property color color: Style.skin.glow

    Repeater {
        model: 4
        delegate: Item {
            id: corner
            required property int index
            readonly property bool rightward: index % 2 === 1
            readonly property bool downward: index > 1
            x: rightward ? root.width - width : 0
            y: downward ? root.height - height : 0
            width: root.reach
            height: root.reach

            Rectangle {
                y: corner.downward ? parent.height - height : 0
                width: parent.width
                height: root.thickness
                color: root.color
            }
            Rectangle {
                x: corner.rightward ? parent.width - width : 0
                width: root.thickness
                height: parent.height
                color: root.color
            }
        }
    }
}
