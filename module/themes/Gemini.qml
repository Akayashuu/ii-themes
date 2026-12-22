import QtQuick
import qs.modules.kit.core

Theme {
    card: "#0e1118"
    accent: "#6c9bff"
    text: "#e3e8f4"

    scene: PixelScene {
        property real pulsed: 0
        readonly property var spectrum: ["#4f8dff", "#7d83f0", "#a878d8", "#d96f8c", "#f2a65a"]

        function paintSparkle(context, centreX, centreY, radius) {
            const span = Math.ceil(radius);
            for (let y = -span; y <= span; y++) {
                for (let x = -span; x <= span; x++) {
                    if (Math.sqrt(Math.abs(x)) + Math.sqrt(Math.abs(y)) > Math.sqrt(radius) + 0.08)
                        continue;
                    const progress = (x + y + span * 1.2) / (span * 2.4) * (spectrum.length - 1) + 0.6 * Math.sin(pulsed * 0.5);
                    const step = Math.floor(progress + dither(x + 32, y + 32));
                    const ink = spectrum[Math.max(0, Math.min(spectrum.length - 1, step))];
                    paintPixels(context, Math.round(centreX) + x, Math.round(centreY) + y, 1, stormy ? tint : faded(ink));
                }
            }
        }

        onAdvanced: pulsed += asleep ? 0 : 0.06 + agitation * 0.4
        onDrawn: context => {
            paintStars(context, 16, 4);
            const count = asleep ? 2 : 3 + Math.round(level * 11);
            for (let index = 0; index < count; index++) {
                const size = 1.5 + 2.8 * Math.abs(Math.sin(pulsed + index * 1.9));
                const x = 4 + scatter(index + 2) * (columns - 8);
                const y = 3 + scatter(index + 33) * (rows - 6);
                if (Math.abs(x - 45) > 16)
                    paintSparkle(context, x, y, size);
            }
            const orbit = pulsed * 0.7;
            const spread = asleep ? 0 : 9;
            paintSparkle(context, 45 + Math.cos(orbit) * spread, 12.5 + Math.sin(orbit) * 2, 10 + Math.sin(pulsed) * 1.5);
            paintSparkle(context, 45 - Math.cos(orbit) * spread, 12.5 - Math.sin(orbit) * 2, asleep ? 6 : 7 - Math.sin(pulsed) * 1.5);
            if (asleep)
                paintSnore(context, 56, 5);
        }
    }
}
