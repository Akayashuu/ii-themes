import QtQuick
import qs.modules.kit.core

BarWorld {
    id: root
    required property var blaze
    required property bool possessed
    required property var flyerFrames
    required property var flyerInks
    readonly property int pool: Math.round(rows * (0.05 + level * 0.09))

    onSettled: context => {
        for (let y = 0; y < rows; y++) {
            const share = Math.max(0, (y / rows - 0.45) / 0.55);
            for (let x = 0; x < columns; x++) {
                const wall = Math.abs(x - centre) / centre;
                const heat = share * share * 1.8 + (wall > 0.82 ? 0.35 : 0);
                if (heat > dither(x, y) + 0.1)
                    paintPixels(context, x, y, 1, over(blaze[heat > 1.3 + dither(x, y) * 0.5 ? 2 : 1], 0.75));
            }
        }
        for (const [x, bottom] of [[4, 0.34], [columns - 6, 0.22]]) {
            for (let y = 0; y < rows * bottom; y += 5) {
                paintBlock(context, x, y, 3, 3, over(blaze[4], 0.4));
                paintPixels(context, x + 1, y + 1, 1, ground);
                paintBlock(context, x + 1, y + 3, 1, 2, over(blaze[4], 0.28));
            }
        }
    }

    onDrawn: context => {
        for (let x = 0; x < columns; x++) {
            const swell = Math.sin(x * 0.34 + time * 0.16) * 1.6 + Math.sin(x * 0.13 - time * 0.09) * 2.2;
            const top = Math.round(rows - pool + swell);
            paintPixels(context, x, top, 1, blaze[5]);
            for (let y = top + 1; y < rows; y++) {
                const streak = Math.sin(x * 0.19 + y * 1.1 + time * 0.07) + Math.sin(y * 0.7 - x * 0.11 - time * 0.05);
                paintPixels(context, x, y, 1, y < top + 2 ? blaze[4] : y < top + 5 || streak > 1.35 ? blaze[3] : blaze[2]);
            }
        }
        for (let index = 0; index < 16; index++) {
            const climb = wrap(scatter(index + 3) + drift * (0.002 + 0.002 * scatter(index + 20)), 1);
            const x = Math.round(scatter(index + 50) * columns + 2 * Math.sin(climb * 22 + index));
            const y = Math.round(rows - pool - climb * rows * 0.75);
            paintPixels(context, x, y, 1, climb < 0.35 ? blaze[4] : climb < 0.7 ? blaze[3] : blaze[2]);
        }
        const flight = patrol(13, 0.35);
        const flyer = flyerFrames[Math.floor(time / 2) % flyerFrames.length];
        stamp(context, flight.back ? mirrored(flyer) : flyer, flight.x, upper.middle - 5 + 6 * Math.sin(time * 0.09), flyerInks);
    }

    Idol {
        readonly property real window: root.lower.height * root.pixelSize
        visible: window > 70
        width: parent.width
        height: root.lower.bottom * root.pixelSize
        blaze: root.blaze
        grain: root.pixelSize
        beat: root.time
        girth: 21
        centre: Qt.point(width / 2, (root.lower.top + root.lower.height * 0.5) * root.pixelSize + 6)
        gaze: Qt.point(0.8 * Math.sin(root.time * 0.025), 0.3 * Math.sin(root.time * 0.04))
        possessed: root.possessed
        waking: root.asleep || root.time % 71 < 3 ? 0 : 1
        fury: root.stormy ? 1 : root.agitation * 0.8
        roar: 0.2 + root.agitation * 0.8
    }
}
