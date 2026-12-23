import QtQuick

Canvas {
    id: root
    required property var frames
    property color color: Style.text
    property color highlight: Style.accent
    property int pixelSize: 2
    property var inks: ({})
    property bool mirrored: false
    property int interval: 420
    property int step: 0
    readonly property bool concealed: y + height <= (parent?.concealed ?? 0)
    readonly property var rows: frames[step % frames.length] ?? []

    implicitWidth: (rows[0]?.length ?? 0) * pixelSize
    implicitHeight: rows.length * pixelSize
    antialiasing: false
    smooth: false

    onRowsChanged: requestPaint()
    onColorChanged: requestPaint()
    onHighlightChanged: requestPaint()
    onInksChanged: requestPaint()
    onMirroredChanged: requestPaint()
    onVisibleChanged: requestPaint()

    onPaint: {
        const context = getContext("2d");
        context.reset();
        const palette = Object.assign({ "#": color, "o": highlight }, inks);
        rows.forEach((row, y) => {
            for (let x = 0; x < row.length; x++) {
                const ink = palette[row[mirrored ? row.length - 1 - x : x]];
                if (!ink)
                    continue;
                context.fillStyle = ink;
                context.fillRect(x * pixelSize, y * pixelSize, pixelSize, pixelSize);
            }
        });
    }

    Beat {
        running: root.visible && !root.concealed && root.frames.length > 1
        interval: root.interval
        onTriggered: root.step++
    }
}
