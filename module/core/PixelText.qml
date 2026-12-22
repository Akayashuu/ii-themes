import QtQuick

Canvas {
    id: root
    property string text: ""
    property color color: Style.text
    property color shade: "transparent"
    property int pixelSize: 2
    readonly property var glyphs: PixelFont.layout(text)
    readonly property var look: [glyphs, color, shade, pixelSize]
    readonly property int depth: shade.a > 0 ? 1 : 0

    implicitWidth: Math.max(1, glyphs.length + depth) * pixelSize
    implicitHeight: (8 + depth) * pixelSize
    antialiasing: false
    smooth: false

    onLookChanged: requestPaint()
    onVisibleChanged: requestPaint()

    function engrave(context, ink, offset) {
        context.fillStyle = ink;
        glyphs.forEach((bits, column) => {
            for (let row = 0; row < 8; row++) {
                if (bits >> row & 1)
                    context.fillRect((column + offset) * pixelSize, (row + offset) * pixelSize, pixelSize, pixelSize);
            }
        });
    }

    onPaint: {
        const context = getContext("2d");
        context.reset();
        if (depth)
            engrave(context, shade, 1);
        engrave(context, color, 0);
    }
}
