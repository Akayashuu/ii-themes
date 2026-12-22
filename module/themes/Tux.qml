import QtQuick
import qs.modules.kit.core

Theme {
    card: "#0a1018"
    accent: "#5fe0c0"
    text: "#eaf2f7"

    readonly property var penguinFrames: [
        [
            "...####...",
            "..######..",
            "..#e##e#..",
            "..##oo##..",
            "..#oooo#..",
            ".##wwww##.",
            "##wwwwww##",
            "##wwwwww##",
            "#.wwwwww.#",
            "..wwwwww..",
            "...wwww...",
            ".ooo..oo.."
        ],
        [
            "...####...",
            "..######..",
            "..#e##e#..",
            "..##oo##..",
            "..#oooo#..",
            ".##wwww##.",
            "##wwwwww##",
            "##wwwwww##",
            "#.wwwwww.#",
            "..wwwwww..",
            "...wwww...",
            "..oo..ooo."
        ]
    ]

    scene: PixelScene {
        property real walked: 20
        readonly property int ice: rows - 4

        function paintAurora(context) {
            for (let x = 0; x < columns; x++) {
                const crest = 4 + 3 * Math.sin(x * 0.07 + time * 0.03) + 2 * Math.sin(x * 0.19 - time * 0.05);
                const reach = asleep ? 3 : 4 + level * 14 + 3 * Math.sin(x * 0.5 + time * 0.08);
                for (let y = Math.max(0, Math.floor(crest)); y < Math.min(ice, crest + reach); y++) {
                    const strength = 1 - (y - crest) / reach;
                    const shade = Math.floor(strength * 3 + dither(x, y));
                    if (shade > 0)
                        paintPixels(context, x, y, 1, blend(Style.card, y - crest > reach * 0.55 && !asleep && !stormy ? "#9a6bff" : tint, shade * 0.2));
                }
            }
        }

        onAdvanced: walked += 0.2 + agitation * 1.8
        onDrawn: context => {
            paintStars(context, 20, 17, 16);
            paintAurora(context);
            paintBlock(context, 0, ice, columns, 4, faded("#a9cfe2"));
            paintBlock(context, 0, ice, columns, 1, faded("#eefaff"));
            for (let x = 0; x < columns; x += 9)
                paintBlock(context, x + Math.floor(scatter(x) * 5), ice + 2, 4, 1, faded("#7fb0c9"));
            for (let bird = 0; bird < 3; bird++) {
                const path = walked + bird * 14;
                const x = asleep ? 22 + bird * 16 : Math.floor(path % (columns + 46)) - 12;
                const waddle = asleep ? 0 : Math.floor(path / 2) % 2;
                const penguin = penguinFrames[waddle];
                paintSprite(context, penguin, x, ice + 1 - penguin.length + bird % 2, { "#": "#1a212b", "w": faded("#f4f8fb"), "e": asleep ? "#1a212b" : "#ffffff", "o": faded("#ffb02e") }, "#4b5b70");
            }
            if (asleep)
                paintSnore(context, 65, ice - 13);
        }
    }
}
