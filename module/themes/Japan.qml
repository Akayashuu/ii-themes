import QtQuick
import qs.modules.kit.core

Theme {
    card: "#17111a"
    accent: "#ff9ebb"
    text: "#f9ecf1"

    readonly property var toriiFrames: [
        [
            "###############",
            ".#############.",
            "...#.......#...",
            "..###########..",
            "...#.......#...",
            "...#.......#...",
            "...#.......#...",
            "...#.......#..."
        ]
    ]

    scene: PixelScene {
        property real fallen: 0
        readonly property int ground: rows - 3

        function paintFuji(context) {
            for (let y = 6; y < ground; y++) {
                const half = 4 + Math.pow((y - 6) / (ground - 6), 1.25) * 27;
                for (let x = -Math.round(half); x <= half; x++) {
                    const snow = y < 11 + Math.abs(Math.sin(x * 0.7)) * 3;
                    const shadow = x / half + dither(x + 64, y) * 0.5 > 0.35;
                    paintPixels(context, 40 + x, y, 1, faded(snow ? (shadow ? "#c9c3d9" : "#fbf5fa") : shadow ? "#3d3556" : "#544a75"));
                }
            }
        }

        function paintPetals(context) {
            const count = asleep ? 0 : 8 + Math.round(level * 40);
            for (let index = 0; index < count; index++) {
                const speed = 0.4 + scatter(index + 4) * 0.6;
                const x = wrap(scatter(index) * columns - fallen * speed * 1.3 + Math.sin(fallen * 0.2 + index) * 2, columns);
                const y = wrap(scatter(index + 50) * rows + fallen * speed * 0.6, rows);
                const turned = Math.floor(fallen * 0.3 + index) % 2;
                paintBlock(context, x, y, turned ? 2 : 1, 1, index % 3 ? tint : "#ffd9e5");
            }
        }

        onAdvanced: fallen += 0.25 + agitation * 1.8
        onDrawn: context => {
            paintDisc(context, 60, 8, 7, faded(stormy ? "#ff3b4a" : "#e8394f"));
            paintFuji(context);
            paintBlock(context, 0, ground, columns, 3, blend(Style.card, Style.track, 0.8));
            for (let x = 1; x < columns; x += 5)
                paintPixels(context, x + Math.floor(time / 8) % 5, ground + 1, 3, Style.muted);
            paintSprite(context, toriiFrames[0], 7, ground - 8, { "#": faded("#e04a3f") }, faded("#ff7a66"));
            paintPetals(context);
            if (asleep)
                paintSnore(context, 48, 3);
        }
    }
}
