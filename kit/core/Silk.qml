import QtQuick

Ribbon {
    property real flow: world.travel * 0.05
    property real girth: 22
    property real lift: 0
    property real wander: 13
    property real body: 0

    fragmentShader: Qt.resolvedUrl("../shaders/silk.frag.qsb")
}
