import QtQuick

Rectangle {
    id: root
    required property real ratio
    property color fillColor: MachineSettings.neutral
    implicitHeight: 3
    radius: height / 2
    color: MachineSettings.track

    Rectangle {
        width: parent.width * Math.max(0, Math.min(1, root.ratio))
        height: parent.height
        radius: parent.radius
        color: root.fillColor

        Behavior on width {
            NumberAnimation { duration: 350; easing.type: Easing.OutCubic }
        }
    }
}
