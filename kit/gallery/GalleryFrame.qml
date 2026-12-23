import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property int place
    required property bool held
    required property bool worn
    readonly property alias opening: opening
    readonly property color wood: worn ? Style.skin.glow : Tones.blend(Style.barGround, Style.skin.ink, held ? 0.7 : 0.26)
    property real sway: 0

    onHeldChanged: {
        if (held && Style.animated)
            swinging.restart();
    }

    SequentialAnimation {
        id: swinging
        NumberAnimation {
            target: root
            property: "sway"
            to: root.place % 2 ? 2.2 : -2.2
            duration: 130
            easing.type: Easing.OutSine
        }
        NumberAnimation {
            target: root
            property: "sway"
            to: 0
            duration: 900
            easing.type: Easing.OutElastic
        }
    }

    Item {
        anchors.fill: parent
        transformOrigin: Item.Top
        rotation: root.sway

        Rectangle {
            x: parent.width / 2 - width / 2
            width: 5
            height: 5
            radius: Style.pixelated ? 0 : 3
            color: Style.skin.dim
        }
        Repeater {
            model: 2
            delegate: Rectangle {
                required property int index
                x: root.width / 2
                y: 2
                width: root.width * 0.2
                height: 1
                color: Style.skin.edge
                transformOrigin: Item.Left
                rotation: index ? 180 - 17 : 17
                antialiasing: true
            }
        }
        Rectangle {
            y: 14
            width: parent.width
            height: parent.height - y
            radius: Style.radius
            color: root.wood

            Item {
                id: opening
                anchors.fill: parent
                anchors.margins: root.worn || root.held ? 4 : 3
            }
        }
    }
}
