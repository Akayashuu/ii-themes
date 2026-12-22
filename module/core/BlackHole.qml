import QtQuick

ShaderEffect {
    property real phase: 0
    property real beat: 0
    property real grain: 3
    property real girth: 60
    property real lean: 0.2
    property real heat: 0.5
    property real ember: 0
    property real pallor: 0
    property vector2d centre: Qt.vector2d(width / 2, height / 2)
    readonly property vector2d extent: Qt.vector2d(width, height)

    fragmentShader: Qt.resolvedUrl("../shaders/singularity.frag.qsb")
}
