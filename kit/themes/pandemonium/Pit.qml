import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property var blaze
    required property var vitals
    required property var readings
    property bool possessed: false
    property point gaze: Qt.point(0, 0)
    property real beat: 0
    readonly property int grain: 2
    readonly property real middle: height - 46

    PixelScene {
        anchors.fill: parent
        pixelSize: root.grain
        vitals: root.vitals
        cue: root.readings.map(reading => Math.round(reading.ratio * 100) + String(reading.warning)).join()
        readonly property int heart: Math.round(columns / 2)
        readonly property int level: Math.round(root.middle / pixelSize)
        readonly property real flatness: 0.31
        readonly property int terrace: Math.max(7, Math.floor((heart - 22) / Math.max(1, root.readings.length)))
        onDrawn: context => {
            const outer = heart - 3;
            const depth = Math.ceil(outer * flatness) + 10;
            const stones = [root.blaze[0], blend(root.blaze[0], root.blaze[1], 0.6), root.blaze[1], root.blaze[2]];
            for (let y = -depth; y <= depth; y++) {
                for (let x = -outer; x <= outer; x++) {
                    const radius = Math.hypot(x, y / flatness);
                    if (radius > outer)
                        continue;
                    const ring = Math.floor((outer - radius) / terrace);
                    const reading = root.readings[ring];
                    const across = (outer - radius) - ring * terrace;
                    if (!reading) {
                        paintPixels(context, heart + x, level + y, 1, stones[dither(x + 96, y + 96) > 0.5 ? 0 : 1]);
                        continue;
                    }
                    if (across < 1.2 || across > terrace - 1.4) {
                        paintPixels(context, heart + x, level + y, 1, across < 1.2 ? stones[3] : stones[0]);
                        continue;
                    }
                    const turn = Math.abs(Math.atan2(x, y / flatness)) / Math.PI;
                    if (asleep || turn > reading.ratio) {
                        paintPixels(context, heart + x, level + y, 1, dither(x + 96, y + 96) > 0.7 ? stones[2] : stones[1]);
                        continue;
                    }
                    const swell = Math.sin(turn * 24 * (outer - ring * terrace) / outer - time * 0.24 + ring * 2) * 0.5 + 0.5;
                    const front = reading.ratio - turn < 0.02;
                    const heat = front ? 5 : Math.min(4, 2 + Math.floor(swell * 1.9 + dither(x + 96, y + 96) * 0.9));
                    paintPixels(context, heart + x, level + y, 1, reading.warning && heat < 5 ? blend(root.blaze[heat], Style.alert, 0.55) : root.blaze[heat]);
                }
            }
        }
    }

    Idol {
        width: parent.width
        height: root.middle + 14
        blaze: root.vitals.asleep ? [0, 0.12, 0.24, 0.42, 0.6, 0.8].map(strength => Qt.tint(Style.card, Qt.alpha(Style.muted, strength))) : root.blaze
        grain: root.grain
        beat: root.vitals.asleep ? 0 : root.beat
        girth: 52
        centre: Qt.point(width / 2, root.middle - 44)
        gaze: root.gaze
        possessed: root.possessed
        waking: root.vitals.asleep || root.beat % 97 < 3 ? 0 : 1
        fury: root.vitals.stormy ? 1 : root.vitals.asleep ? 0 : root.vitals.agitation * 0.9
        roar: root.vitals.asleep ? 0 : 0.15 + root.vitals.agitation * 0.85
    }
}
