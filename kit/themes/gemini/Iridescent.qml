import QtQuick
import qs.modules.kit.core

Canvas {
    id: script
    property string text: ""
    property int size: 46
    property var inks: Style.theme.dawn
    readonly property var look: [text, size, inks, gauge.font.family, width]
    implicitWidth: Math.ceil(gauge.implicitWidth) + 4
    implicitHeight: Math.ceil(gauge.implicitHeight)
    onLookChanged: requestPaint()
    onPaint: {
        const context = getContext("2d");
        context.reset();
        const paint = context.createLinearGradient(0, 0, width, 0);
        inks.forEach((ink, index) => paint.addColorStop(index / (inks.length - 1), ink));
        context.fillStyle = paint;
        context.font = `bold ${size}px "${gauge.font.family}"`;
        context.textBaseline = "alphabetic";
        context.fillText(text, 0, gauge.baselineOffset);
    }

    KitLabel {
        id: gauge
        visible: false
        font.pixelSize: script.size
        font.weight: Font.Bold
        text: script.text
    }
}
