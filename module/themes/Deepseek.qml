import QtQuick
import qs.modules.kit.core

Theme {
    card: "#070d1f"
    accent: "#5b7cff"
    text: "#e2e8ff"

    readonly property var whaleFrames: [
        [
            "#.#..........########......",
            "###.......##############...",
            ".##.....##################.",
            ".###..#####################",
            "..##################e######",
            "...########################",
            "....######wwwwwwwwwwwwwwwww",
            "......####wwwwwwwwwwwwwww..",
            "........###.wwwwwwwwww.....",
            ".........###..............."
        ],
        [
            ".............########......",
            "#.#.......##############...",
            "###.....##################.",
            ".###..#####################",
            "..##################e######",
            "...########################",
            "....######wwwwwwwwwwwwwwwww",
            "......####wwwwwwwwwwwwwww..",
            "........###.wwwwwwwwww.....",
            ".........###..............."
        ]
    ]

    scene: PixelScene {
        property real swum: 34

        function paintDepths(context) {
            for (let y = 0; y < rows; y++) {
                for (let x = 0; x < columns; x++) {
                    const ray = 0.35 * Math.max(0, Math.sin((x + y * 0.8) * 0.16 + time * 0.02));
                    const light = (1 - y / rows) * 0.75 + ray * (1 - y / rows);
                    const shade = Math.floor(light * 3 + dither(x, y));
                    if (shade > 0)
                        paintPixels(context, x, y, 1, blend(Style.card, tint, shade * 0.13));
                }
            }
        }

        function paintBubbles(context) {
            const count = asleep ? 3 : 6 + Math.round(level * 26);
            for (let index = 0; index < count; index++) {
                const rise = wrap(scatter(index) * rows + time * (0.08 + scatter(index + 7) * 0.12 + agitation * 0.4), rows);
                const x = scatter(index + 30) * columns + Math.sin(time * 0.1 + index) * 1.5;
                const size = index % 5 === 0 ? 2 : 1;
                paintBlock(context, x, rows - rise, size, size, blend(Style.card, Style.text, 0.35 + scatter(index + 12) * 0.4));
            }
        }

        onAdvanced: swum += 0.3 + agitation * 1.8
        onDrawn: context => {
            paintDepths(context);
            paintBubbles(context);
            const whale = whaleFrames[asleep ? 0 : Math.floor(time / 6) % 2];
            const x = asleep ? 30 : Math.floor(swum % (columns + 30)) - 29;
            const y = Math.round(8 + Math.sin(time * 0.07) * (asleep ? 1 : 3));
            paintSprite(context, whale, x, y, { "#": faded(stormy ? "#d94a58" : "#4d6bfe"), "w": faded("#dfe6ff"), "e": "#050a1c" }, faded(stormy ? "#ff9aa3" : "#93a7ff"));
            if (asleep)
                paintSnore(context, x + 28, y);
        }
    }
}
