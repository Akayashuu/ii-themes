import QtQuick
import qs.modules.kit.core

Theme {
    card: "#170f0a"
    accent: "#ff8205"
    text: "#fff0c3"

    readonly property var mistralFrames: [
        [
            "#...#",
            "##.##",
            "#####",
            "#.#.#",
            "#...#"
        ]
    ]

    scene: PixelScene {
        property real blown: 0
        readonly property var stripes: ["#ffd800", "#ffaf00", "#ff8205", "#fa500f", "#e10500"]

        function paintWind(context) {
            const gusts = asleep ? 0 : 5 + Math.round(level * 20);
            for (let index = 0; index < gusts; index++) {
                const length = 4 + Math.floor(scatter(index + 3) * 9);
                const x = Math.floor(wrap(scatter(index) * 110 + blown * (0.6 + scatter(index + 8)), columns + 20)) - 14;
                const y = Math.floor(scatter(index + 40) * (rows - 3));
                const curl = Math.round(Math.sin(blown * 0.1 + index));
                const ink = blend(Style.card, stormy ? tint : stripes[index % 5], 0.42);
                paintPixels(context, x, y, length, ink);
                paintPixels(context, x + length, y + curl, 2, ink);
            }
        }

        function paintMonogram(context) {
            mistralFrames[0].forEach((row, line) => {
                const sway = asleep ? 0 : Math.round(Math.sin(time * 0.18 + line * 0.8) * (0.6 + agitation * 2));
                for (let column = 0; column < row.length; column++) {
                    if (row[column] === "#")
                        paintBlock(context, 30 + column * 5 + sway, 3 + line * 4, 5, 4, faded(stripes[line]));
                }
            });
        }

        function paintCat(context) {
            const cat = asleep ? PixelArt.sleepingCat[0] : PixelArt.cat[time % 46 < 3 ? 2 : Math.floor(time / 7) % 2];
            paintSprite(context, cat, 68, rows - 2 - cat.length, { "#": "#33241b", "e": "#ffd800" }, faded("#ff8205"));
            if (asleep)
                paintSnore(context, 82, rows - 12);
        }

        onAdvanced: blown += 0.6 + agitation * 4
        onDrawn: context => {
            paintWind(context);
            paintMonogram(context);
            stripes.forEach((ink, index) => paintBlock(context, index * columns / 5, rows - 2, columns / 5 + 1, 1, faded(ink)));
            paintCat(context);
        }
    }
}
