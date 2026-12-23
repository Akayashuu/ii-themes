import QtQuick

Item {
    id: root
    required property var inks
    readonly property int count: inks.length
    readonly property alias texture: strip

    Canvas {
        id: row
        readonly property var look: [root.inks, width]
        antialiasing: false
        width: Math.max(1, root.count)
        height: 1
        onLookChanged: requestPaint()
        onPaint: {
            const context = getContext("2d");
            context.reset();
            root.inks.forEach((ink, place) => {
                context.fillStyle = ink;
                context.fillRect(place, 0, 1, 1);
            });
        }
    }

    ShaderEffectSource {
        id: strip
        visible: false
        smooth: false
        hideSource: true
        sourceItem: row
        textureSize: Qt.size(row.width, 1)
    }
}
