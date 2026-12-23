import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property size size
    required property bool taken
    readonly property color beam: Style.skin.glow
    readonly property int notch: 24
    property real sweep: 0

    Rectangle {
        anchors.fill: parent
        color: "transparent"
        border.width: 1
        border.color: Qt.alpha(root.beam, 0.35)
    }

    Reticle {
        anchors.fill: parent
        anchors.margins: -7
        reach: Math.max(6, Math.min(34, root.width / 3, root.height / 3))
        thickness: 3
        color: root.beam
    }

    Repeater {
        model: Math.floor(root.width / root.notch)
        delegate: Rectangle {
            required property int index
            readonly property bool major: index % 5 === 0
            x: index * root.notch
            y: root.height - height
            width: 1
            height: major ? 9 : 4
            color: Qt.alpha(root.beam, major ? 0.8 : 0.45)
        }
    }
    Repeater {
        model: Math.floor(root.height / root.notch)
        delegate: Rectangle {
            required property int index
            readonly property bool major: index % 5 === 0
            y: index * root.notch
            width: major ? 9 : 4
            height: 1
            color: Qt.alpha(root.beam, major ? 0.8 : 0.45)
        }
    }

    Item {
        anchors.centerIn: parent
        width: 28
        height: 28
        visible: !root.taken && root.width > 90 && root.height > 90
        opacity: 0.7

        Repeater {
            model: 4
            delegate: Rectangle {
                required property int index
                readonly property bool upright: index < 2
                readonly property bool far: index % 2 === 1
                x: upright ? 13 : (far ? 18 : 0)
                y: upright ? (far ? 18 : 0) : 13
                width: upright ? 2 : 10
                height: upright ? 10 : 2
                color: root.beam
            }
        }
    }

    Rectangle {
        y: root.sweep * (parent.height - height)
        width: parent.width
        height: 2
        visible: !root.taken && Style.animated
        color: Qt.alpha(root.beam, 0.3)
    }

    NumberAnimation on sweep {
        running: root.visible && !root.taken && Style.animated
        loops: Animation.Infinite
        from: 0
        to: 1
        duration: 2600
        easing.type: Easing.InOutSine
    }
}
