import QtQuick
import qs.modules.kit.core

Theme {
    card: "#0d1114"
    accent: "#8fc7c9"
    text: "#f2f4f4"

    scene: PixelScene {
        property real turned: 0
        readonly property int tower: 66
        readonly property int lantern: 5

        function seaAt(x) {
            const base = rows * (0.92 - level * 0.3);
            const swell = asleep ? 0.4 : 0.7 + agitation * 2.4;
            return Math.round(base + swell * (Math.sin(x * 0.16 + time * 0.16) + 0.5 * Math.sin(x * 0.37 - time * 0.23)));
        }

        function paintBeam(context) {
            const sweep = Math.cos(turned);
            const length = Math.abs(sweep) * 62;
            const side = sweep < 0 ? -1 : 1;
            for (let step = 2; step < length; step++) {
                const half = step * 0.12;
                for (let y = -Math.round(half); y <= Math.round(half); y++) {
                    const x = tower + 2 + side * step;
                    if (x >= 0 && x < columns && (1 - step / 66) * 0.75 > dither(x, y + 32))
                        paintPixels(context, x, lantern + y, 1, "#ffe9a8");
                }
            }
        }

        function paintLighthouse(context) {
            for (let y = lantern + 2; y < rows; y++) {
                const half = 2 + Math.floor((y - lantern) / 7);
                paintBlock(context, tower + 2 - half, y, half * 2 + 1, 1, faded(Math.floor((y - lantern - 2) / 4) % 2 ? "#f4f4f0" : "#d8404b"));
            }
            paintBlock(context, tower - 1, lantern + 1, 7, 1, faded("#5a656b"));
            paintBlock(context, tower + 1, lantern - 1, 3, 2, asleep ? Style.track : "#fff3c4");
            paintBlock(context, tower, lantern - 2, 5, 1, faded("#d8404b"));
            paintBlock(context, tower + 2, lantern - 3, 1, 1, faded("#d8404b"));
            for (let x = tower - 8; x < tower + 14; x++)
                paintBlock(context, x, rows - 5 - Math.round(scatter(x) * 2 - Math.abs(x - tower - 3) * 0.3), 1, 9, "#2c3438");
        }

        function paintFlag(context) {
            paintBlock(context, 8, 2, 1, rows - 2, Style.muted);
            for (let x = 0; x < 21; x++) {
                const wave = asleep ? Math.round(x * 0.2) : Math.round(Math.sin(x * 0.35 - time * (0.2 + agitation * 0.4)) * (x / 14));
                for (let y = 0; y < 9; y++) {
                    const canton = x < 9 && y < 4;
                    const ermine = canton && (x % 4 === 1 && y % 3 === 0 || x % 4 === 3 && y % 3 === 1);
                    const black = canton ? ermine : y % 2 === 0;
                    paintPixels(context, 9 + x, 3 + y + wave, 1, black ? "#23282b" : faded("#f4f4f0"));
                }
            }
        }

        function paintSea(context) {
            for (let x = 0; x < columns; x++) {
                const surface = seaAt(x);
                paintBlock(context, x, surface, 1, 1, blend(Style.card, tint, 0.95));
                for (let y = surface + 1; y < rows; y++)
                    paintPixels(context, x, y, 1, blend(Style.card, tint, (y - surface) * 0.12 < dither(x + time, y) ? 0.55 : 0.32));
            }
        }

        onAdvanced: turned += 0.05 + agitation * 0.3
        onDrawn: context => {
            paintStars(context, 14, 8, 14);
            if (!asleep)
                paintBeam(context);
            paintFlag(context);
            paintLighthouse(context);
            paintSea(context);
            if (asleep)
                paintSnore(context, tower + 8, 6);
        }
    }
}
