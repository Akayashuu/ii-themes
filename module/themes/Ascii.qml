import QtQuick
import qs.modules.kit.core

Theme {
    card: "#0a0e14"
    accent: "#55c2f0"
    text: "#dbe5ef"

    readonly property var orcaFrames: [
        [
            "............##............",
            "............###...........",
            "............####..........",
            "#.........#########.......",
            "##.....###ss##########....",
            ".###.####ss#######www###..",
            "..#################wwww###",
            ".###.#####################",
            "##.....####www######wwwww.",
            "#........wwwwwwwwwwwwwww..",
            "..............####........",
            ".............###.........."
        ],
        [
            "............##............",
            "............###...........",
            "............####..........",
            "..........#########.......",
            "#......###ss##########....",
            "####.####ss#######www###..",
            "..#################wwww###",
            "..##.#####################",
            ".##....####www######wwwww.",
            ".##......wwwwwwwwwwwwwww..",
            "#.............####........",
            ".............###.........."
        ]
    ]

    scene: PixelScene {
        property real swum: 6
        readonly property int leapEvery: 3
        readonly property var shades: [0.95, 0.62, 0.38, 0.2].map(strength => blend(Style.card, tint, strength))
        readonly property var stars: [[7, 3], [19, 7], [31, 2], [44, 5], [58, 3], [69, 8], [81, 2], [86, 6]]

        function surfaceAt(x) {
            const calm = rows * (0.62 - 0.36 * Math.max(0, Math.min(1, level)));
            const swell = asleep ? 0.5 : 0.8 + agitation * 2.2;
            return Math.round(calm + swell * (Math.sin(x * 0.13 + time * 0.14) + 0.5 * Math.sin(x * 0.31 - time * 0.21)));
        }

        function shadeAt(x, y, depth) {
            if (depth === 0)
                return 0;
            const shimmer = 0.45 * Math.sin(x * 0.17 + y * 0.6 + time * 0.12);
            const darkness = 0.7 + depth * 0.2 + shimmer;
            const dithered = Math.floor(darkness + dither(x, y));
            return Math.max(0, Math.min(shades.length - 1, dithered));
        }

        function paintSky(context) {
            stars.forEach(([x, y], index) => {
                const twinkling = (time + index * 9) % 40 < 6;
                paintPixels(context, x, y, 1, twinkling ? Style.text : Style.track);
            });
        }

        function paintWater(context) {
            const surfaces = Array.from({ length: columns }, (unused, x) => surfaceAt(x));
            for (let y = 0; y < rows; y++) {
                let start = 0;
                let current = -1;
                for (let x = 0; x <= columns; x++) {
                    const shade = x < columns && y >= surfaces[x] ? shadeAt(x, y, y - surfaces[x]) : -1;
                    if (shade === current)
                        continue;
                    if (current >= 0)
                        paintPixels(context, start, y, x - start, shades[current]);
                    start = x;
                    current = shade;
                }
            }
        }

        function paintOrca(context) {
            const frame = orcaFrames[asleep ? 0 : Math.floor(time / 3) % 2];
            const span = columns + frame[0].length;
            const lap = Math.floor(swum / span);
            const x = asleep ? Math.round((columns - frame[0].length) / 2) : Math.floor(swum % span) - frame[0].length;
            const progress = (x - columns * 0.2) / (columns * 0.4);
            const leaping = awake && lap % leapEvery === 0 && progress > 0 && progress < 1;
            const resting = Math.min(rows - frame.length, surfaceAt(x + 12) + (asleep ? -3 : 2));
            const y = Math.max(0, Math.round(resting - (leaping ? Math.sin(progress * Math.PI) * 10 : 0)));
            paintSprite(context, frame, x, y, { "#": "#1b2430", "w": "#f4f8fb", "s": "#6b7b8d" });
            if (asleep)
                paintSnore(context, x + 26, y);
        }

        onAdvanced: swum += 0.35 + agitation * 1.8
        onDrawn: context => {
            paintSky(context);
            paintWater(context);
            if (awake || asleep)
                paintOrca(context);
        }
    }
}
