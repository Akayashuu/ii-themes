import QtQuick
import qs.modules.kit.core

Canvas {
    property int place: 0
    property real ratio: 0
    property real sweep: ratio
    property color hue: Style.accent

    Behavior on sweep {
        NumberAnimation { duration: 600; easing.type: Easing.OutCubic }
    }
    onSweepChanged: requestPaint()
    onHueChanged: requestPaint()
    onPaint: {
        const context = getContext("2d");
        const radius = width / 2 - 8 - place * 18;
        const arc = (ink, turn) => {
            context.strokeStyle = ink;
            context.beginPath();
            context.arc(width / 2, height / 2, radius, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * turn);
            context.stroke();
        };
        context.reset();
        context.lineWidth = 13;
        context.lineCap = "round";
        arc(Style.card, 1);
        arc(Qt.alpha(hue, 0.18), 1);
        if (sweep > 0)
            arc(hue, Math.min(0.999, sweep));
    }
}
