import QtQuick
import qs.modules.kit.core

Theme {
    card: "#120d1f"
    accent: "#c084ff"
    text: "#f0e6fa"

    readonly property var carFrames: [
        [
            "....#####.....",
            "...#ww#ww#....",
            ".############.",
            "##############",
            "..oo.....oo..."
        ]
    ]

    scene: PixelScene {
        property real driven: 10
        readonly property int street: rows - 4
        readonly property int sunRadius: 12
        readonly property int middle: Math.round(columns / 2)
        readonly property color wall: blend(Style.card, Style.accent, 0.2)
        readonly property color dusk: asleep ? Style.muted : stormy ? Style.alert : "#ff5fa2"
        readonly property color dawn: asleep ? Style.neutral : "#ffc15e"
        readonly property var buildings: {
            const blocks = [];
            for (let x = 0, index = 0; x < columns; index++) {
                const breadth = 6 + Math.floor(scatter(index + 3) * 5);
                const distance = Math.abs(x + breadth / 2 - middle) / middle;
                blocks.push({ x, breadth, height: Math.round(4 + distance * 9 + scatter(index + 17) * 5) });
                x += breadth + 1;
            }
            return blocks;
        }

        function paintSun(context) {
            const centre = street - 9;
            for (let y = -sunRadius; y <= sunRadius; y++) {
                const half = Math.floor(Math.sqrt(sunRadius * sunRadius - y * y));
                const slit = y > 0 && (y + Math.floor(time / 12)) % 4 === 0;
                if (centre + y < 0 || centre + y >= street || half < 1 || slit)
                    continue;
                for (let x = -half; x <= half; x++) {
                    const warmth = (y + sunRadius) / (sunRadius * 2);
                    paintPixels(context, middle + x, centre + y, 1, warmth > dither(middle + x, y + 16) ? dusk : dawn);
                }
            }
        }

        function paintBuildings(context) {
            buildings.forEach(({ x, breadth, height }, block) => {
                for (let y = street - height; y < street; y++)
                    paintPixels(context, x, y, breadth, wall);
                for (let y = street - height + 2; y < street - 1; y += 2) {
                    for (let column = x + 1; column < x + breadth - 1; column += 2) {
                        const seed = block * 97 + y * 13 + column;
                        const flicker = scatter(seed + Math.floor((time + seed) / 60)) * 0.12;
                        const lit = !asleep && scatter(seed) + flicker < level;
                        paintPixels(context, column, y, 1, lit ? (stormy ? Style.alert : dawn) : Style.card);
                    }
                }
            });
        }

        function paintStreet(context) {
            paintPixels(context, 0, street, columns, tint);
            for (let y = street + 1; y < rows; y++)
                paintPixels(context, 0, y, columns, blend(Style.card, Style.track, 0.6));
            for (let x = 2; x < columns; x += 8)
                paintPixels(context, x, rows - 1, 4, Style.muted);
        }

        function paintCar(context) {
            const car = carFrames[0];
            const lane = columns + car[0].length + 12;
            const x = asleep ? 16 : Math.floor(driven % lane) - car[0].length;
            const y = rows - 1 - car.length + (awake && time % 8 === 0 ? -1 : 0);
            if (awake) {
                for (let step = 0; step < 11; step++) {
                    for (let line = 2; line < 4; line++) {
                        if (1 - step / 11 > dither(x + step + 32, line))
                            paintPixels(context, x + car[0].length + step, y + line, 1, "#ffe9a8");
                    }
                }
            }
            paintSprite(context, car, x, y, { "#": "#e2476f", "w": asleep ? "#2a2438" : "#9fe8ff", "o": "#08060d" }, "#ff8fab");
            if (asleep)
                paintSnore(context, x + 15, y - 1);
        }

        onAdvanced: driven += 0.4 + agitation * 3
        onDrawn: context => {
            paintSun(context);
            paintBuildings(context);
            paintStreet(context);
            paintCar(context);
        }
    }
}
