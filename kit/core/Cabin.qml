import QtQuick

Item {
    id: root
    default property alias content: room.data
    property alias desk: desk.data
    property alias title: hall.title
    property alias status: hall.status
    property alias vitals: hall.vitals
    property alias relief: hall.relief
    property alias module: hall.module
    property real radius: Style.pixelated ? 0 : 14
    property real berth: 292
    readonly property int margin: 14

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: Style.barGround
        border.width: 1
        border.color: Style.skin.edge
    }

    Hall {
        id: hall
        width: root.berth
        height: parent.height
        radius: root.radius
        topRightRadius: 0
        bottomRightRadius: 0

        Column {
            id: desk
            x: 12
            y: hall.skyline
            width: parent.width - 24
            spacing: Style.skin.gap
        }
    }
    Rectangle {
        x: root.berth
        width: 1
        height: parent.height
        color: Style.skin.edge
    }

    Item {
        id: room
        x: root.berth + root.margin
        y: root.margin
        width: root.width - x - root.margin
        height: root.height - root.margin * 2
    }
}
