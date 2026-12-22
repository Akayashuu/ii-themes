import QtQuick

ShaderEffect {
    property real swirl: 0
    property real grain: 3
    property vector2d centre: Qt.vector2d(0, 0)
    property color tint: "#ffffff"
    readonly property vector2d extent: Qt.vector2d(width, height)

    fragmentShader: Qt.resolvedUrl("../shaders/accretion.frag.qsb")
}
