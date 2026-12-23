import QtQuick

ShaderEffect {
    required property var blaze
    property int grain: 3
    property real beat: 0
    readonly property vector2d extent: Qt.vector2d(width, height)
    readonly property color pitch: blaze[0]
    readonly property color umber: blaze[1]
    readonly property color blood: blaze[2]
    readonly property color ember: blaze[3]
    readonly property color gold: blaze[4]
    readonly property color core: blaze[5]

    width: Math.ceil((parent?.width ?? 0) / grain)
    height: Math.ceil((parent?.height ?? 0) / grain)
    scale: grain
    transformOrigin: Item.TopLeft
    layer.enabled: grain > 1
    layer.smooth: false
}
