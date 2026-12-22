import QtQuick
import qs.modules.kit.core

Theme {
    card: "#0c0c14"
    accent: "#b36bff"
    text: "#ebe9f5"

    scene: PixelScene {
        property real fallen: 0
        readonly property int across: Math.floor(columns / 3)
        readonly property int down: Math.floor(rows / 3)
        readonly property var inks: ["#4fd8f0", "#f5d547", "#b36bff", "#62d66b", "#ff5f6d", "#5b7cff", "#ff9f43"]
        readonly property var pieces: [
            [[0, 0], [1, 0], [2, 0], [3, 0]],
            [[0, 0], [1, 0], [0, 1], [1, 1]],
            [[1, 0], [0, 1], [1, 1], [2, 1]],
            [[1, 0], [2, 0], [0, 1], [1, 1]],
            [[0, 0], [1, 0], [1, 1], [2, 1]],
            [[0, 0], [0, 1], [1, 1], [2, 1]],
            [[2, 0], [0, 1], [1, 1], [2, 1]]
        ]

        function stackAt(column) {
            const uneven = scatter(Math.floor(column / 2) + 3) * 2.4 - 1.2;
            return Math.max(0, Math.min(down - 2, Math.round(level * (down - 2) + uneven)));
        }

        function paintCell(context, column, row, ink) {
            const tone = faded(stormy ? tint : ink);
            paintBlock(context, column * 3, row * 3 + 2, 3, 3, blend(Style.card, tone, 0.55));
            paintBlock(context, column * 3, row * 3 + 2, 2, 2, tone);
        }

        function paintFalling(context, slot) {
            const journey = down + 2;
            const path = fallen + slot * 4;
            const round = Math.floor(path / journey) * 7 + slot * 31;
            const piece = Math.floor(scatter(round) * pieces.length);
            const column = Math.floor(slot * across / 3 + scatter(round + 11) * (across / 3 - 4));
            const landing = Math.min(...pieces[piece].map(([x, y]) => down - 1 - stackAt(column + x) - y));
            const row = Math.min(landing, Math.floor(path % journey) - 1);
            pieces[piece].forEach(([x, y]) => {
                if (row + y >= 0)
                    paintCell(context, column + x, row + y, inks[piece]);
            });
        }

        onAdvanced: fallen += 0.1 + agitation * 0.8
        onDrawn: context => {
            for (let column = 0; column < across; column++) {
                for (let row = 0; row < down; row++) {
                    if (row >= down - stackAt(column))
                        paintCell(context, column, row, inks[Math.floor(scatter(Math.floor(column / 2) * 13 + Math.floor((row + column % 2) / 2)) * inks.length)]);
                    else
                        paintPixels(context, column * 3 + 1, row * 3 + 3, 1, Style.track);
                }
            }
            if (asleep)
                paintSnore(context, 42, 5);
            else
                [0, 1, 2].forEach(slot => paintFalling(context, slot));
        }
    }
}
