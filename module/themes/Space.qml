import QtQuick
import qs.modules.kit.core

Theme {
    card: "#0b0a18"
    accent: "#9b8cff"
    text: "#e6e3f7"

    readonly property var rocketFrames: [
        [
            "..##...........",
            "..####.........",
            "...########r...",
            "..####ee####rr.",
            "..####ee####rrr",
            "...########r...",
            "..####.........",
            "..##..........."
        ]
    ]

    scene: PixelScene {
        property real travelled: 0
        readonly property int starCount: 34
        readonly property var nebula: [0.55, 0.36, 0.2].map(strength => blend(Style.card, tint, strength))
        readonly property var moon: Qt.point(74, 7)
        readonly property int moonRadius: 5

        function paintStarfield(context) {
            for (let index = 0; index < starCount; index++) {
                const layer = 1 + index % 3;
                const lane = columns + 8;
                const offset = scatter(index) * lane - travelled * layer * 0.4;
                const x = Math.floor(((offset % lane) + lane) % lane);
                const y = Math.floor(scatter(index + 50) * rows);
                const streak = 1 + Math.floor(agitation * layer * 2);
                paintPixels(context, x, y, streak, blend(Style.card, Style.text, 0.2 + layer * 0.22));
            }
        }

        function paintMoon(context) {
            for (let y = -moonRadius; y <= moonRadius; y++) {
                for (let x = -moonRadius; x <= moonRadius; x++) {
                    if (x * x + y * y > moonRadius * moonRadius + 2)
                        continue;
                    const light = 0.75 - (x + y) / (moonRadius * 2.6);
                    const strength = light > dither(x + 8, y + 8) ? 0.7 : 0.3;
                    paintPixels(context, moon.x + x, moon.y + y, 1, blend(Style.card, Style.neutral, strength));
                }
            }
        }

        function paintNebula(context) {
            const ceiling = rows * (0.95 - level * 0.6);
            for (let x = 0; x < columns; x++) {
                const drift = x + travelled * 0.5;
                const crest = ceiling + 2.4 * Math.sin(drift * 0.09) + 1.6 * Math.sin(drift * 0.23 + 1.7);
                for (let y = Math.max(0, Math.floor(crest)); y < rows; y++) {
                    const density = (y - crest) / rows * 2.6 + 0.12 * Math.sin(drift * 0.3 + y * 0.7);
                    const shade = Math.floor(density * 2 + dither(x, y));
                    if (shade > 0)
                        paintPixels(context, x, y, 1, nebula[Math.max(0, nebula.length - shade)]);
                }
            }
        }

        function paintRocket(context) {
            const rocket = rocketFrames[0];
            const x = Math.round(columns * 0.36);
            const y = Math.round(rows * 0.32 + Math.sin(time * (asleep ? 0.04 : 0.11)) * (asleep ? 1.5 : 2.5));
            if (awake) {
                const thrust = 3 + Math.round(agitation * 16) + time % 3;
                [[3, 0], [4, 0], [2, 3], [5, 3]].forEach(([line, shortening]) => {
                    for (let step = 0; step < thrust - shortening; step++) {
                        const heat = 1 - step / thrust;
                        if (heat > dither(step + time, line) * 0.8)
                            paintPixels(context, x + 1 - step, y + line, 1, heat > 0.65 ? "#fff1b8" : heat > 0.35 ? "#ffb347" : "#ff6a3d");
                    }
                });
            }
            paintSprite(context, rocket, x, y, { "#": "#b8c3d6", "e": asleep ? "#2b3040" : "#49c6ff", "r": "#ff5d6c" }, "#eef3fa");
            if (asleep)
                paintSnore(context, x + 17, y);
        }

        onAdvanced: travelled += asleep ? 0.05 : 0.4 + agitation * 3
        onDrawn: context => {
            paintStarfield(context);
            paintMoon(context);
            paintNebula(context);
            paintRocket(context);
        }
    }
}
