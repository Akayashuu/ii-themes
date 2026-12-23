import QtQuick

Item {
    id: root
    required property var blaze
    property int grain: 3
    property real beat: 0
    property real girth: height / 3.4
    property point centre: Qt.point(width / 2, height * 0.6)
    property point gaze: Qt.point(0, 0)
    property bool possessed: false
    property real waking: 1
    property real fury: 0.4
    property real roar: 0.3

    Behavior on waking {
        enabled: Style.animated
        NumberAnimation {
            duration: 420
            easing.type: Easing.OutCubic
        }
    }
    Behavior on fury {
        enabled: Style.animated
        NumberAnimation {
            duration: 600
        }
    }

    Molten {
        readonly property real girth: root.girth / grain
        readonly property vector2d centre: Qt.vector2d(Math.round(root.centre.x / grain), Math.round(root.centre.y / grain))
        readonly property vector2d gaze: Qt.vector2d(root.gaze.x, root.gaze.y)
        readonly property real guise: root.possessed ? 1 : 0
        readonly property real waking: root.waking
        readonly property real fury: root.fury
        readonly property real roar: root.roar
        blaze: root.blaze
        grain: root.grain
        beat: root.beat
        fragmentShader: Qt.resolvedUrl("../shaders/idol.frag.qsb")
    }
}
