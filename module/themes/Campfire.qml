import QtQuick
import qs.modules.kit.core

Theme {
    card: "#14100d"
    accent: "#ff9a3c"
    text: "#f3e6d8"

    scene: PixelScene {
        property var heat: []
        readonly property int hearth: 56
        readonly property real reach: 5 + level * 9
        readonly property var embers: [
            blend(Style.card, tint, 0.3),
            blend(Style.card, tint, 0.62),
            tint,
            blend(tint, Qt.color("#ffe27a"), 0.6),
            Qt.color("#fff3c4")
        ]

        function fuelAt(x) {
            const distance = Math.abs(x - hearth) / reach;
            if (asleep || distance >= 1)
                return 0;
            return (1 - distance * distance * 0.75) * (0.75 + Math.random() * 0.25);
        }

        function burn() {
            const next = heat.length === columns * rows ? heat : new Array(columns * rows).fill(0);
            const cooling = 1.8 / (rows * (0.6 + agitation * 0.8));
            for (let x = 0; x < columns; x++)
                next[(rows - 1) * columns + x] = fuelAt(x);
            for (let y = 0; y < rows - 1; y++) {
                for (let x = 0; x < columns; x++) {
                    const inward = Math.sign(hearth - x) * (Math.random() < 0.3 ? 1 : 0);
                    const wind = Math.random() < 0.35 ? Math.floor(Math.random() * 3) - 1 : inward;
                    const source = Math.max(0, Math.min(columns - 1, x + wind));
                    next[y * columns + x] = Math.max(0, next[(y + 1) * columns + source] - Math.random() * cooling);
                }
            }
            heat = next;
        }

        function paintNight(context) {
            for (let index = 0; index < 9; index++) {
                const twinkling = (time + index * 9) % 50 < 6;
                paintPixels(context, Math.floor(scatter(index + 7) * columns), Math.floor(scatter(index + 31) * 9), 1, twinkling ? Style.text : Style.track);
            }
            for (let x = 0; x < columns; x++) {
                const glow = asleep ? 0 : 0.75 - Math.abs(x - hearth) / (reach * 2.6);
                for (let y = rows - 2; y < rows; y++)
                    paintPixels(context, x, y, 1, glow > dither(x, y) ? embers[0] : blend(Style.card, Style.track, 0.7));
            }
        }

        function paintFlames(context) {
            for (let y = 0; y < rows - 1; y++) {
                for (let x = 0; x < columns; x++) {
                    const warmth = heat[y * columns + x] ?? 0;
                    if (warmth < 0.12)
                        continue;
                    const shade = Math.floor(warmth * embers.length + (dither(x, y) - 0.5) * 0.7);
                    paintPixels(context, x, y, 1, embers[Math.max(0, Math.min(embers.length - 1, shade))]);
                }
            }
        }

        function paintLogs(context) {
            const half = Math.round(reach * 0.9);
            paintPixels(context, hearth - half, rows - 3, half * 2, "#6b4630");
            paintPixels(context, hearth - half - 2, rows - 2, half * 2 + 4, "#4a2f20");
            for (let x = hearth - half; x < hearth + half; x += 5)
                paintPixels(context, x, rows - 2, 1, asleep ? "#6b4630" : embers[2]);
        }

        function paintSmoke(context) {
            for (let puff = 0; puff < 5; puff++) {
                const rise = (time * 0.25 + puff * 4) % 20;
                const x = Math.round(hearth + Math.sin(rise * 0.4 + puff) * 2);
                paintPixels(context, x, Math.round(rows - 4 - rise), 2, blend(Style.card, Style.muted, 0.7 - rise * 0.03));
            }
        }

        function paintCat(context) {
            const fur = { "#": "#2e2733", "e": "#ffd75e" };
            const rim = asleep ? "#5a5060" : blend(Qt.color("#2e2733"), tint, 0.6);
            if (asleep) {
                const curled = PixelArt.sleepingCat[0];
                paintSprite(context, curled, 14, rows - 1 - curled.length, fur, rim);
                paintSnore(context, 28, rows - 11);
                return;
            }
            const frame = time % 46 < 3 ? 2 : Math.floor(time / 7) % 2;
            const cat = PixelArt.cat[frame];
            paintSprite(context, cat, 10, rows - 1 - cat.length, fur, rim);
        }

        function kindle() {
            if (columns < 1 || rows < 1)
                return;
            for (let round = 0; round < rows; round++)
                burn();
        }

        onColumnsChanged: kindle()
        onRowsChanged: kindle()
        onAdvanced: burn()
        onDrawn: context => {
            paintNight(context);
            paintFlames(context);
            paintLogs(context);
            if (asleep)
                paintSmoke(context);
            paintCat(context);
        }
    }
}
