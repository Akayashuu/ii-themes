import QtQuick
import qs.modules.kit.core
import qs.modules.kit.machines
import qs.modules.kit.overview

Theme {
    id: theme
    card: "#0a0e14"
    accent: "#55c2f0"
    text: "#dbe5ef"
    focalHeight: 185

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

    skin: Skin {
        plate: Qt.alpha("#06131f", 0.72)
        edge: Qt.alpha(Style.accent, 0.55)
        words: ({
            music: Lang.tr("Orca song"),
            day: Lang.tr("The tide"),
            tasks: Lang.tr("To do"),
            promethee: Lang.tr("Logbook"),
            level: Lang.tr("Depth"),
            apps: Lang.tr("Today's crew"),
            crypto: Lang.tr("24 h tide"),
            coins: Lang.tr("Watched shoals"),
            portfolio: Lang.tr("Treasure chest")
        })
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: sea

            PixelScene {
                anchors.fill: parent
                still: true
                vitals: sea.vitals
                cue: sea.outline
                onDrawn: context => {
                    paintStars(context, Math.round(columns / 4), 3, sea.horizon / 3 - 14);
                    const shades = [0.5, 0.36, 0.26, 0.18, 0.11].map(strength => blend(Style.card, tint, strength));
                    const surfaces = Array.from({ length: columns }, (unused, x) => Math.round(sea.surfaceAt(x * 3) / 3));
                    for (let y = 0; y < rows; y++) {
                        let start = 0;
                        let current = -1;
                        for (let x = 0; x <= columns; x++) {
                            const depth = x < columns ? (y - surfaces[x]) / (rows - surfaces[x]) * shades.length : -1;
                            const ray = 0.5 * Math.max(0, Math.sin((x + y * 0.7) * 0.11));
                            const shade = x < columns && y >= surfaces[x] + 5 ? Math.min(shades.length - 1, Math.max(0, Math.floor(depth - ray + dither(x, y)))) : -1;
                            if (shade === current)
                                continue;
                            if (current >= 0)
                                paintPixels(context, start, y, x - start, shades[current]);
                            start = x;
                            current = shade;
                        }
                    }
                    for (let x = 0; x < columns; x++) {
                        const dune = 4 + Math.round(2 * Math.sin(x * 0.09) + Math.sin(x * 0.31));
                        paintBlock(context, x, rows - dune, 1, dune, blend(Style.card, faded("#d9b77a"), 0.34));
                        paintPixels(context, x, rows - dune, 1, blend(Style.card, faded("#d9b77a"), 0.6));
                    }
                    for (let root = 6; root < columns - 2; root += 7 + Math.floor(scatter(root) * 40)) {
                        const tall = 12 + Math.floor(scatter(root) * 14);
                        for (let step = 0; step < tall; step++)
                            paintBlock(context, root + Math.round(Math.sin(step * 0.5 + root)), rows - 5 - step, 2, 1, blend(Style.card, faded("#4fc48a"), step % 4 ? 0.5 : 0.75));
                    }
                }
            }

            PixelScene {
                id: swell
                readonly property real crest: sea.horizon - sea.swing / 2
                y: Math.round(crest / 3) * 3 - 24
                width: parent.width
                height: Math.round(sea.swing / 3) * 3 + 48
                vitals: sea.vitals
                onDrawn: context => {
                    const swing = asleep ? 0.6 : 1.2 + agitation * 3;
                    for (let x = 0; x < columns; x++) {
                        const calm = Math.round((sea.surfaceAt(x * 3) - y) / 3);
                        const top = Math.round(calm + swing * (Math.sin(x * 0.13 + time * 0.14) + 0.5 * Math.sin(x * 0.31 - time * 0.21)));
                        paintBlock(context, x, top, 1, 1, blend(Style.card, tint, 0.98));
                        paintBlock(context, x, top + 1, 1, 2, blend(Style.card, tint, 0.72));
                        paintBlock(context, x, top + 3, 1, Math.max(1, calm + 7 - top - 3), blend(Style.card, tint, 0.5));
                    }
                }
            }

            PixelSprite {
                id: orca
                readonly property real middle: sea.asleep ? sea.width / 2 : sea.crossing(sea.travel * 4.8, 260) + 78
                readonly property real progress: Math.min(1, sea.wrap(middle - 60, 420) / 210)
                frames: orcaFrames
                interval: 270
                inks: ({ "#": "#1b2430", "w": "#f4f8fb", "s": "#6b7b8d" })
                x: sea.snap(middle - 39)
                y: sea.snap(sea.surfaceAt(middle) + (sea.asleep ? -12 : 9 - 66 * Math.sin(progress * Math.PI)))
                rotation: sea.asleep || progress === 1 ? 0 : -26 * Math.cos(progress * Math.PI)
            }

            Repeater {
                model: sea.awake ? Math.round(sea.width / 36) : 0
                delegate: Rectangle {
                    required property int index
                    readonly property real rise: sea.wrap(sea.beat * (1.2 + sea.vitals.agitation * 5) + index * 61, sea.height - sea.surfaceAt(x) - 24)
                    width: index % 3 ? 3 : 6
                    height: width
                    color: "transparent"
                    border.color: Qt.alpha(Style.text, 0.5)
                    border.width: index % 3 ? 3 : 1
                    x: 20 + index * 36
                    y: sea.snap(sea.height - 14 - rise)
                }
            }
        }
    }

    Override {
        slot: "machines.popup"

        MachineStage {
            radius: 14

            MachineWorld {
                id: ocean
                implicitHeight: 408

                PixelText {
                    x: 15
                    y: 15
                    text: ocean.machine.name
                    color: Style.text
                }
                PixelText {
                    anchors.right: parent.right
                    anchors.rightMargin: 15
                    y: 15
                    text: ocean.asleep ? Lang.tr("low tide") : ocean.machine.status
                    color: Style.muted
                }

                Column {
                    id: abyss
                    anchors {
                        left: parent.left
                        right: parent.right
                        bottom: parent.bottom
                        margins: 15
                        bottomMargin: 21
                    }
                    spacing: 8

                    Row {
                        spacing: 9

                        PixelText {
                            pixelSize: 5
                            text: ocean.lead.headline.value
                            color: ocean.tone(ocean.lead, Style.text)
                            shade: Qt.alpha("#000000", 0.45)
                        }
                        KitLabel {
                            y: 20
                            color: Style.neutral
                            text: `${ocean.lead.headline.unit} ${ocean.lead.caption}`
                        }
                    }
                    Repeater {
                        model: [ocean.lead, ...ocean.others]
                        delegate: Row {
                            id: sounding
                            required property var modelData
                            spacing: 9

                            KitLabel {
                                width: 42
                                text: sounding.modelData.label.toLowerCase()
                                color: Style.neutral
                            }
                            GaugeBar {
                                width: abyss.width - 164
                                ratio: sounding.modelData.ratio
                                fillColor: ocean.tone(sounding.modelData, Style.accent)
                            }
                            KitLabel {
                                width: 104
                                horizontalAlignment: Text.AlignRight
                                color: ocean.tone(sounding.modelData, Style.text)
                                text: sounding.modelData.summary
                            }
                        }
                    }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 15

                        Repeater {
                            model: ocean.disks.slice(0, 3)
                            delegate: Column {
                                id: chest
                                required property var modelData
                                spacing: 4

                                KitLabel {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    font.pixelSize: 11
                                    text: chest.modelData.label
                                }
                                PixelSprite {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    pixelSize: 3
                                    readonly property bool full: chest.modelData.ratio > 0.5
                                    inks: ({ "g": ocean.asleep ? Style.muted : ocean.tone(chest.modelData, "#ffd75e"), "b": ocean.asleep ? "#4b545e" : "#8a5a34", "d": ocean.asleep ? "#333b44" : "#5e3a20" })
                                    frames: [full ? [".gg.gggg.g..", "bbbbbbbbbbbb", "bddddggddddb", "bbbbbggbbbbb", "bddddddddddb", "bbbbbbbbbbbb"] : [".bbbbbbbbbb.", "bbbbbbbbbbbb", "bddddggddddb", "bbbbbggbbbbb", "bddddddddddb", "bbbbbbbbbbbb"]]
                                }
                                KitLabel {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    font.pixelSize: 11
                                    color: ocean.tone(chest.modelData, Style.neutral)
                                    text: chest.modelData.summary
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                const bob = Math.round(Math.sin(time * 0.18));
                const lamp = lit && time % 23 !== 0;
                if (lamp)
                    disc(context, 5, distance => distance > 2 && (Math.round(distance) + time) % 3 === 0 ? over("#ffe27a", 0.45) : null, 16, 5 + bob);
                paintBlock(context, 9, 3 + bob, 5, 1, "#6fb7d6");
                paintBlock(context, 14, 4 + bob, 1, 1, "#6fb7d6");
                paintBlock(context, 15, 4 + bob, 3, 3, lamp ? "#fff3b0" : over(Style.text, 0.4));
                stamp(context, [
                    ".....####.....",
                    "#...#######...",
                    "##.#########..",
                    ".########ww##.",
                    ".########we###",
                    "..############",
                    ".#######t.t.t.",
                    "##.#####......",
                    "#...######t.t#",
                    "......#######."
                ], 2, 6 + bob, { "#": "#2f7fa8", "w": "#ffffff", "e": "#06131c", "t": "#ffffff" });
            }
        }
    }

    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                const shut = time % 70 > 64 ? 1 : 0;
                disc(context, 7, (distance, angle, x, y) => distance > 6.4 ? "#8fb9c9" : x + y < -7 ? "#ffffff" : distance > 5 && x + y > 5 ? "#b9d6e2" : "#eef8fc", centre, 7 + shut);
                engrave(context, "#0b4a66", centre, 7 + shut);
                for (let line = 0; line < 5; line++) {
                    const half = 10 - Math.floor(line * line * 0.4);
                    for (let x = -half; x <= half; x++)
                        paintPixels(context, centre + x, 13 + line, 1, line === 0 && x % 4 === 0 ? ground : (x + 12) % 4 === 0 ? "#c9506f" : "#ff8fa8");
                }
            }
        }
    }

    Override {
        slot: "bar.world"

        BarWorld {
            readonly property int shore: upper.top + Math.round(upper.height * (0.62 - level * 0.4))
            readonly property var hull: ({ "#": "#1b2430", "w": "#f4f8fb", "s": "#6b7b8d" })

            function swellAt(x) {
                return Math.round(shore + (0.8 + agitation * 2) * (Math.sin(x * 0.2 + time * 0.16) + 0.5 * Math.sin(x * 0.45 - time * 0.23)));
            }

            onSettled: context => {
                sprinkle(context, 40, 3, over(Style.text, 0.4), Style.text);
                const shades = [0.62, 0.5, 0.4, 0.31, 0.23, 0.16].map(strength => over(tint, strength));
                for (let y = shore; y < rows; y++) {
                    const depth = (y - shore) / (rows - shore) * shades.length;
                    for (let x = 0; x < columns; x++)
                        paintPixels(context, x, y, 1, shades[Math.max(0, Math.min(shades.length - 1, Math.floor(depth - 0.5 + dither(x, y))))]);
                }
                for (let x = 0; x < columns; x++) {
                    const dune = 4 + Math.round(2 * Math.sin(x * 0.2));
                    paintBlock(context, x, lower.bottom - dune, 1, dune, over("#d9b77a", 0.55));
                    paintPixels(context, x, lower.bottom - dune, 1, over("#d9b77a", 0.85));
                }
            }
            onDrawn: context => {
                for (let x = 0; x < columns; x++) {
                    const crest = swellAt(x);
                    paintBlock(context, x, crest - 1, 1, 1, "#bfeaff");
                    paintBlock(context, x, crest, 1, shore + 5 - crest, over(tint, 0.85));
                }
                const visit = patrol(26, 0.34);
                const above = visit.lap % 2 === 0;
                const arc = Math.sin(Math.max(0, Math.min(1, (visit.x + 20) / 40)) * Math.PI);
                const y = above ? shore + 6 - Math.round(arc * 15) : lower.middle - 8 + Math.round(3 * Math.sin(time * 0.1));
                const frame = orcaFrames[Math.floor(time / 3) % 2];
                stamp(context, visit.back ? mirrored(frame) : frame, visit.x, y, hull);
                for (let index = 0; index < 16; index++) {
                    const bubble = drop(index, 0.7);
                    const rise = rows - bubble.y;
                    if (rise > shore + 6)
                        paintBlock(context, bubble.x + Math.round(Math.sin(time * 0.1 + index)), rise, bubble.grain > 0.7 ? 2 : 1, bubble.grain > 0.7 ? 2 : 1, over("#d8f3ff", 0.7));
                }
                for (const [root, tall] of [[3, 24], [7, 15], [27, 20]]) {
                    for (let step = 0; step < tall; step++)
                        paintBlock(context, root + Math.round(1.4 * Math.sin(step * 0.35 + time * 0.07 + root)), lower.bottom - 4 - step, 2, 1, over("#4fc48a", step % 4 ? 0.7 : 1));
                }
                for (let index = 0; index < 5; index++) {
                    const fish = Math.floor(wrap(time * (0.2 + index * 0.05) + index * 13, columns + 10)) - 5;
                    paintSprite(context, ["#..##.", "######", "#..##."], fish, lower.top + 8 + index * 5, { "#": index % 2 ? "#ffb347" : "#ff7a66" }, "#ffd98a");
                }
            }
        }
    }

    Override {
        slot: "overview.realm"

        Circuit {
            board: "#0c1a2b"
            copper: "#2f7fae"
            pulses: ["#55c2f0", "#dbe5ef"]
            mascot: theme.orcaFrames
            mascotColor: "#3a4d63"
            mascotInks: ({ "w": "#f4f8fb", "s": "#6b7b8d" })
            silkscreen: "ORCA 8-BIT REV 5"
        }
    }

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
