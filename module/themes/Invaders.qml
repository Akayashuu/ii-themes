import QtQuick
import qs.modules.kit.core

Theme {
    card: "#08080c"
    accent: "#6dff8a"
    text: "#eaf5ec"

    readonly property var invaderFrames: [
        [
            "..#..#..",
            ".######.",
            "##e##e##",
            "########",
            ".#.##.#.",
            "#......#"
        ],
        [
            "..#..#..",
            ".######.",
            "##e##e##",
            "########",
            "..#..#..",
            ".#.##.#."
        ]
    ]

    readonly property var cannonFrames: [
        [
            "...#...",
            ".#####.",
            "#######"
        ]
    ]

    scene: PixelScene {
        property real marched: 0
        readonly property int fleet: 16
        readonly property int alive: asleep ? 0 : Math.max(1, Math.round(level * fleet))
        readonly property int cannon: Math.floor(4 + bounce(marched * 1.3, columns - 15))

        function paintFleet(context) {
            const shift = Math.floor(bounce(marched * 0.5, 9));
            for (let index = 0; index < alive; index++) {
                const lane = index % 8;
                const rank = Math.floor(index / 8);
                const invader = invaderFrames[Math.floor(marched / 4 + rank) % 2];
                const ink = stormy ? tint : ["#6dff8a", "#ff7ad9"][rank];
                paintSprite(context, invader, shift + lane * 10 + 1, 1 + rank * 7, { "#": ink, "e": Style.card }, ink);
            }
        }

        function paintShots(context) {
            const flight = rows - 4;
            for (let shot = 0; shot < 2; shot++) {
                const age = wrap(marched * 1.6 + shot * flight / 2, flight);
                const origin = Math.floor(4 + bounce((marched - age / 1.6) * 1.3, columns - 15)) + 3;
                if (age < flight - 13)
                    paintBlock(context, origin, rows - 5 - age, 1, 2, "#ffe27a");
            }
            const bomb = wrap(marched * 0.7, 16);
            paintBlock(context, 8 + Math.floor(scatter(Math.floor(marched * 0.7 / 16)) * 74), 13 + bomb, 1, 2, "#ff7ad9");
        }

        onAdvanced: marched += asleep ? 0 : 0.3 + agitation * 1.8
        onDrawn: context => {
            paintStars(context, 18, 29);
            if (!asleep) {
                paintShots(context);
                paintFleet(context);
            }
            paintSprite(context, cannonFrames[0], asleep ? 42 : cannon, rows - 4, { "#": tint }, tint);
            paintBlock(context, 0, rows - 1, columns, 1, blend(Style.card, tint, 0.5));
            if (asleep)
                paintSnore(context, 51, rows - 8);
        }
    }
}
