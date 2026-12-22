import QtQuick

Canvas {
    id: root
    required property var frames
    property color color: MachineSettings.text
    property color highlight: MachineSettings.accent
    property int pixelSize: 2
    property int interval: 420
    property int step: 0
    readonly property var rows: frames[step % frames.length] ?? []

    implicitWidth: (rows[0]?.length ?? 0) * pixelSize
    implicitHeight: rows.length * pixelSize
    antialiasing: false
    smooth: false

    onRowsChanged: requestPaint()
    onColorChanged: requestPaint()
    onHighlightChanged: requestPaint()
    onVisibleChanged: requestPaint()

    onPaint: {
        const context = getContext("2d");
        context.reset();
        const inks = { "#": color, "o": highlight };
        rows.forEach((row, y) => {
            for (let x = 0; x < row.length; x++) {
                const ink = inks[row[x]];
                if (!ink)
                    continue;
                context.fillStyle = ink;
                context.fillRect(x * pixelSize, y * pixelSize, pixelSize, pixelSize);
            }
        });
    }

    Timer {
        running: root.visible && root.frames.length > 1 && MachineSettings.animated
        repeat: true
        interval: root.interval
        onTriggered: root.step++
    }
}
