import QtQuick

Ribbon {
    property real front: width
    property real wobble: 9

    fragmentShader: Qt.resolvedUrl("../shaders/bands.frag.qsb")
}
