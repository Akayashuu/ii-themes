import QtQuick

Rectangle {
    id: root
    required property real ratio
    property color fillColor: Style.neutral
    implicitHeight: Style.pixelated ? 14 : 3
    radius: height / 2
    color: Style.pixelated ? "transparent" : Style.track

    AsciiBar {
        visible: Style.pixelated
        anchors.fill: parent
        ratio: root.ratio
        fillColor: root.fillColor
    }

    Rectangle {
        visible: !Style.pixelated
        width: parent.width * Math.max(0, Math.min(1, root.ratio))
        height: parent.height
        radius: parent.radius
        color: root.fillColor

        Behavior on width {
            NumberAnimation { duration: 350; easing.type: Easing.OutCubic }
        }
    }
}
