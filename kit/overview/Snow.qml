import QtQuick
import qs.modules.kit.core

Etching {
    property real seed: 0
    property real mode: 0
    property color tint: Style.accent

    grain: 3
    fragmentShader: Qt.resolvedUrl("../shaders/static.frag.qsb")
}
