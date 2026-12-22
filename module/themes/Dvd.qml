import QtQuick
import qs.modules.kit.core

Theme {
    card: "#08080a"
    accent: "#4fd1ff"
    text: "#ececf0"

    readonly property var discFrames: [
        [
            "###..#.#.###.",
            "#..#.#.#.#..#",
            "#..#.#.#.#..#",
            "#..#.#.#.#..#",
            "###...#..###."
        ]
    ]

    scene: PixelScene {
        property real drifted: 14
        readonly property var inks: ["#4fd1ff", "#ff7ad9", "#ffe14f", "#62d66b", "#ff9f43", "#b36bff"]
        readonly property int players: asleep ? 1 : 1 + Math.round(level * 3)

        function paintPlayer(context, index) {
            const logo = discFrames[0];
            const roomX = columns - logo[0].length;
            const roomY = rows - logo.length - 2;
            const path = drifted + index * 47;
            const x = asleep ? roomX / 2 : bounce(path, roomX);
            const y = asleep ? roomY / 2 : bounce(path * 0.61 + index * 9, roomY);
            const hits = Math.floor(path / roomX) + Math.floor((path * 0.61 + index * 9) / roomY);
            const ink = asleep || stormy ? tint : inks[(hits + index * 2) % inks.length];
            paintSprite(context, logo, Math.round(x), Math.round(y), { "#": ink }, ink);
            paintBlock(context, x + 1, y + 6, 11, 1, ink);
        }

        onAdvanced: drifted += asleep ? 0 : 0.35 + agitation * 2
        onDrawn: context => {
            for (let index = players - 1; index >= 0; index--)
                paintPlayer(context, index);
            if (asleep)
                paintSnore(context, 54, 5);
        }
    }
}
