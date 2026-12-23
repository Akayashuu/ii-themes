import QtQuick
import qs.modules.kit.core

Etching {
    property real seed: 1
    property real lakes: 0.5
    property color deep: "#1f4f8f"
    property color water: "#2f74b8"
    property color foam: "#dff2ff"
    property color shore: "#e6cf96"
    property color land: "#6fae4f"
    property color grove: "#4f8f3f"
    property color hill: "#9ccb6a"

    fragmentShader: Qt.resolvedUrl("../shaders/isle.frag.qsb")
}
