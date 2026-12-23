import QtQuick
import qs.modules.kit.core

ShaderEffect {
    id: root
    property int grain: 4
    property int interval: 90
    property bool running: true
    property real beat: 0
    readonly property vector2d extent: Qt.vector2d(width, height)

    width: Math.ceil((parent?.width ?? 0) / grain)
    height: Math.ceil((parent?.height ?? 0) / grain)
    scale: grain
    transformOrigin: Item.TopLeft
    layer.enabled: true
    layer.smooth: false

    Timer {
        running: root.visible && root.running && Style.animated
        repeat: true
        interval: root.interval
        onTriggered: root.beat++
    }
}
