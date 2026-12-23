import QtQuick

ShaderEffect {
    property real swirl: 0
    property real grain: 3
    property real core: 10
    property real reach: 40
    property real tilt: 5.2
    property vector2d centre: Qt.vector2d(0, 0)
    property color tint: "#ffffff"
    readonly property vector2d extent: Qt.vector2d(width, height)

    fragmentShader: Qt.resolvedUrl("../shaders/abyss.frag.qsb")
}
