import QtQuick
import qs.modules.kit.core

Theme {
    card: "#0b1230"
    accent: "#ff8ad1"
    text: "#eef0ff"

    readonly property var flyingCatFrames: [
        [
            "...........#..#",
            ".########..####",
            ".#p##p###.#e#e#",
            "###########oo##",
            ".#p###p########",
            ".########......",
            ".#.#...#.#....."
        ],
        [
            "...........#..#",
            "#########..####",
            ".#p##p###.#e#e#",
            ".##########oo##",
            ".#p###p########",
            ".########......",
            "#.#...#.#......"
        ]
    ]

    scene: PixelScene {
        property real flown: 0
        readonly property var bands: ["#ff5f6d", "#ff9f43", "#ffe14f", "#62d66b", "#4fa8ff", "#a06bff"]
        readonly property int nose: 34 + Math.round(level * 30)

        function paintTrail(context) {
            for (let x = 0; x < nose; x++) {
                const wave = Math.floor((x + Math.floor(flown)) / 5) % 2;
                const fading = x / nose + 0.25;
                if (fading < dither(x + Math.floor(flown), 1))
                    continue;
                bands.forEach((ink, index) => paintPixels(context, x, 9 + index + wave, 1, stormy ? blend(Style.card, tint, 1 - index * 0.12) : ink));
            }
        }

        onAdvanced: flown += asleep ? 0 : 0.5 + agitation * 3
        onDrawn: context => {
            paintStars(context, 30, 13, rows, flown);
            if (!asleep)
                paintTrail(context);
            const cat = flyingCatFrames[asleep ? 0 : Math.floor(flown / 4) % 2];
            const x = asleep ? 36 : nose - 2;
            const y = 8 + (asleep ? 0 : Math.floor(flown / 5) % 2);
            paintSprite(context, cat, x, y, { "#": faded("#a9adc4"), "p": faded("#ff8ad1"), "e": asleep ? "#7c8094" : "#1b1f33", "o": faded("#ffb3c8") }, faded("#d6d9e8"));
            if (asleep)
                paintSnore(context, x + 16, y - 1);
        }
    }
}
