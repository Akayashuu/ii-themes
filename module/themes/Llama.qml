import QtQuick
import qs.modules.kit.core

Theme {
    card: "#10141f"
    accent: "#6fa8ff"
    text: "#e8ecf5"

    readonly property var llamaFrames: [
        [
            ".........#.#.",
            ".........###.",
            ".........#e##",
            ".........####",
            ".........##..",
            "#........##..",
            "###bbbbb###..",
            ".##bobob###..",
            ".##bbbbb###..",
            ".##########..",
            ".#.#....#.#..",
            ".#.#....#.#.."
        ],
        [
            ".........#.#.",
            ".........###.",
            ".........#e##",
            ".........####",
            ".........##..",
            "#........##..",
            "###bbbbb###..",
            ".##bobob###..",
            ".##bbbbb###..",
            ".##########..",
            "..#.#..#.#...",
            "..#.#..#.#..."
        ]
    ]

    scene: PixelScene {
        property real walked: 0

        function paintRidge(context, seed, base, amplitude, speed, strength) {
            for (let x = 0; x < columns; x++) {
                const place = x + walked * speed;
                const peak = Math.abs(wrap(place + seed, 34) - 17) / 17;
                const minor = Math.abs(wrap(place * 1.7 + seed, 23) - 11.5) / 11.5;
                const top = Math.round(base - amplitude * (peak * 0.75 + minor * 0.25));
                paintBlock(context, x, top, 1, rows - top, blend(Style.card, tint, strength));
                if (peak > 0.72)
                    paintBlock(context, x, top, 1, 1 + Math.round((peak - 0.72) * 14), blend(Style.card, Style.text, strength + 0.3));
            }
        }

        function paintMeadow(context) {
            const grass = asleep ? "#4a4f57" : "#4f8f4a";
            paintBlock(context, 0, rows - 3, columns, 3, blend(Style.card, grass, 0.6));
            for (let x = 0; x < columns; x++) {
                const seed = Math.floor(x + walked);
                if (scatter(seed) < 0.4)
                    paintBlock(context, x, rows - 4, 1, 1, faded(scatter(seed + 0.5) < 0.12 ? "#ffd75e" : grass));
            }
        }

        onAdvanced: walked += asleep ? 0 : 0.35 + agitation * 2
        onDrawn: context => {
            paintStars(context, 14, 21, 10);
            paintRidge(context, 0, rows - 5, 6 + level * 13, 0.12, 0.24);
            paintRidge(context, 13, rows - 2, 4 + level * 6, 0.35, 0.4);
            paintMeadow(context);
            const llama = llamaFrames[asleep ? 0 : Math.floor(walked / 3) % 2];
            const y = rows - 2 - llama.length;
            paintSprite(context, llama, 34, y, { "#": faded("#f1e4cf"), "e": "#1b1410", "b": faded("#e2476f"), "o": faded("#ffd75e") }, faded("#fff8ec"));
            if (asleep)
                paintSnore(context, 48, y);
        }
    }
}
