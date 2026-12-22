import QtQuick
import qs.modules.kit.core

Theme {
    card: "#0b1512"
    accent: "#4fc47f"
    text: "#f3f7f2"

    readonly property var snowmanFrames: [
        [
            "..###..",
            ".#####.",
            "..www..",
            ".wewew.",
            ".wwoww.",
            "..www..",
            ".rrrrr.",
            ".wwwww.",
            "wwwewww",
            "wwwwwww",
            "wwwewww",
            ".wwwww."
        ]
    ]

    scene: PixelScene {
        property real fallen: 0
        readonly property int ground: rows - 2 - Math.round(level * 5)
        readonly property var bulbs: ["#ff5964", "#ffd75e", "#5ab8ff", "#ff9ae0"]

        function paintTree(context) {
            const base = ground - 2;
            paintBlock(context, 44, base, 3, 3, faded("#7a4f33"));
            for (let step = 0; step < 16; step++) {
                const half = 1 + Math.floor((step % 6) * 0.9 + step * 0.42);
                const y = base - 16 + step;
                for (let x = -half; x <= half; x++) {
                    const garland = (x * 2 + step * 3 + 60) % 9 === 0;
                    const blinking = Math.floor(time * (0.08 + agitation * 0.3) + x + step) % 3 !== 0;
                    const needle = (x + step) % 4 === 0 ? "#1f6b45" : "#2f8f5b";
                    const bulb = stormy ? tint : bulbs[wrap(x + step, bulbs.length)];
                    paintPixels(context, 45 + x, y, 1, garland && blinking && !asleep ? bulb : faded(needle));
                }
            }
            paintBlock(context, 44, base - 18, 3, 1, faded("#ffd75e"));
            paintBlock(context, 45, base - 19, 1, 3, faded("#ffd75e"));
        }

        function paintGift(context, x, breadth, height, paper) {
            paintBlock(context, x, ground - height, breadth, height, faded(paper));
            paintBlock(context, x + Math.floor(breadth / 2), ground - height, 1, height, faded("#ffd75e"));
            paintBlock(context, x + Math.floor(breadth / 2) - 1, ground - height - 1, 3, 1, faded("#ffd75e"));
        }

        function paintSnow(context) {
            for (let x = 0; x < columns; x++) {
                const top = ground + Math.round(Math.sin(x * 0.11) * 0.8);
                paintBlock(context, x, top, 1, rows - top, faded("#dfeaf2"));
            }
            const count = asleep ? 10 : 34;
            for (let index = 0; index < count; index++) {
                const y = wrap(scatter(index + 70) * rows + fallen * (0.5 + scatter(index) * 0.7), rows);
                const x = wrap(scatter(index + 20) * columns + Math.sin(fallen * 0.15 + index) * 3, columns);
                paintBlock(context, x, y, 1, 1, index % 3 ? "#ffffff" : "#9db4c2");
            }
        }

        onAdvanced: fallen += asleep ? 0.12 : 0.25 + agitation * 1.8
        onDrawn: context => {
            paintTree(context);
            paintGift(context, 56, 7, 5, "#d8404b");
            paintGift(context, 65, 5, 4, "#4f8fe0");
            paintSprite(context, snowmanFrames[0], 16, ground - 11, { "#": "#2b2f36", "w": faded("#eef4f8"), "e": "#22262c", "o": faded("#ff9a3c"), "r": faded("#d8404b") });
            paintSnow(context);
            if (asleep)
                paintSnore(context, 26, ground - 12);
        }
    }
}
