import QtQuick
import qs.modules.common

Canvas {
    id: root
    property var series: []
    property color stroke: Appearance.colors.colOnLayer1
    property real thickness: 1.5
    property bool stepped: false
    readonly property int cell: 2

    onSeriesChanged: requestPaint()
    onStrokeChanged: requestPaint()
    onSteppedChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const context = getContext("2d");
        context.reset();
        if (!series || series.length < 2)
            return;
        if (stepped)
            paintBlocks(context);
        else
            paintCurve(context);
    }

    function heightOf(value) {
        return thickness + (1 - value) * Math.max(0, height - thickness * 2);
    }

    function trace(context) {
        const stride = width / (series.length - 1);
        context.beginPath();
        context.moveTo(0, heightOf(series[0]));
        for (let index = 1; index < series.length; index++)
            context.lineTo(index * stride, heightOf(series[index]));
    }

    function paintCurve(context) {
        const gradient = context.createLinearGradient(0, 0, 0, height);
        gradient.addColorStop(0, Qt.alpha(stroke, 0.28));
        gradient.addColorStop(1, Qt.alpha(stroke, 0));

        trace(context);
        context.lineTo(width, height);
        context.lineTo(0, height);
        context.closePath();
        context.fillStyle = gradient;
        context.fill();

        trace(context);
        context.lineWidth = thickness;
        context.lineJoin = "round";
        context.lineCap = "round";
        context.strokeStyle = stroke;
        context.stroke();
    }

    function paintBlocks(context) {
        const columns = Math.floor(width / cell);
        const rows = Math.floor(height / cell);
        for (let column = 0; column < columns; column++) {
            const value = series[Math.round(column / Math.max(1, columns - 1) * (series.length - 1))];
            const top = Math.round((1 - value) * (rows - 1));
            context.fillStyle = Qt.alpha(stroke, 0.25);
            context.fillRect(column * cell, top * cell, cell, (rows - top) * cell);
            context.fillStyle = stroke;
            context.fillRect(column * cell, top * cell, cell, cell);
        }
    }
}
