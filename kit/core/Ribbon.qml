import QtQuick

ShaderEffect {
    id: root
    required property World world
    property var inks: []
    property real time: world.beat
    property real grain: 3
    readonly property real descent: y
    readonly property real horizon: world.horizon
    readonly property real swing: world.swing
    readonly property real stops: levels.count
    readonly property real dyes: colours.count
    readonly property var relief: levels.texture
    readonly property var palette: colours.texture
    readonly property vector2d extent: Qt.vector2d(width, height)

    width: world.width

    function encoded(level) {
        const depth = Math.round(Math.max(0, Math.min(1, level)) * 65535);
        return Qt.rgba((depth >> 8) / 255, (depth & 255) / 255, 0, 1);
    }

    Strip {
        id: levels
        inks: root.world.relief.map(level => root.encoded(level))
    }

    Strip {
        id: colours
        inks: root.inks
    }
}
