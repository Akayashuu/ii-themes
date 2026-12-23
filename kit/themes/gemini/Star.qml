import QtQuick
import qs.modules.kit.core

Canvas {
    property var inks: Style.theme.spectrum
    property real pinch: 0.2
    readonly property var look: [inks, pinch, width]
    height: width
    onLookChanged: requestPaint()
    onPaint: {
        const context = getContext("2d");
        context.reset();
        const half = width / 2;
        const waist = half * pinch;
        const paint = context.createLinearGradient(width * 0.22, height * 0.78, width * 0.78, height * 0.22);
        inks.forEach((ink, index) => paint.addColorStop(index / (inks.length - 1), ink));
        context.fillStyle = paint;
        context.translate(half, half);
        context.beginPath();
        context.moveTo(0, -half);
        context.bezierCurveTo(waist * 0.5, -waist, waist, -waist * 0.5, half, 0);
        context.bezierCurveTo(waist, waist * 0.5, waist * 0.5, waist, 0, half);
        context.bezierCurveTo(-waist * 0.5, waist, -waist, waist * 0.5, -half, 0);
        context.bezierCurveTo(-waist, -waist * 0.5, -waist * 0.5, -waist, 0, -half);
        context.fill();
    }
}
