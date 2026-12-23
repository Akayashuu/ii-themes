import QtQuick
import qs.modules.kit.core
import qs.modules.kit.machines
import qs.modules.kit.overview

Theme {
    id: theme
    card: "#0b1512"
    accent: "#4fc47f"
    text: "#f3f7f2"
    focalHeight: 145
    outlook: "promethee"

    readonly property var snowmanFrames: [
        [
            "..###..",
            ".#####.",
            "..www..",
            ".wewew.",
            ".wwoww.",
            "..www..",
            ".rrrrr.",
            ".wwwww.",
            "wwwewww",
            "wwwwwww",
            "wwwewww",
            ".wwwww."
        ]
    ]

    readonly property var calm: ({ awake: true, asleep: false, stormy: false, level: 0, agitation: 0 })
    readonly property var bulbs: ["#ff5964", "#ffd75e", "#5ab8ff", "#ff9ae0"]
    readonly property var reindeerFrames: [
        [
            ".......a.a.",
            ".......aaa.",
            "........bbn",
            "........bb.",
            "wbbbbbbbb..",
            ".bbbbbbbb..",
            ".bbbbbbb...",
            ".b.b..b.b..",
            "b..b...b..b"
        ],
        [
            ".......a.a.",
            ".......aaa.",
            "........bbn",
            "........bb.",
            "wbbbbbbbb..",
            ".bbbbbbbb..",
            ".bbbbbbb...",
            "..b.b.b.b..",
            "..b.b.b.b.."
        ]
    ]
    readonly property var sleighFrames: [
        [
            "......rr.......",
            ".....rrrrw.....",
            ".gg..wssw......",
            "gygg.wwww......",
            "ggggrrwwr.....y",
            "gggyrrrrr....yy",
            "mmmmmmmmmmmmmm.",
            ".mmmmmmmmmmmm..",
            "..mmmmmmmmmm...",
            "...y....y.....y",
            ".yyyyyyyyyyyyy."
        ]
    ]
    readonly property var chaletFrames: [
        [
            "..............kk....",
            ".........ww...kk....",
            ".......wwwwww.kk....",
            ".....wwwwwwwwwkk....",
            "...wwwwwttttwwwww...",
            ".wwwwttttttttttwwww.",
            "wwwttttttttttttttwww",
            "..ttttttttttttttttt.",
            "..tllltttddttllltt..",
            "..tlylttddddtlyltt..",
            "..tllltttdydtllltt..",
            "..ttttttddddtttttt.."
        ]
    ]

    skin: Skin {
        frame: ["#c8313f", "#fbf6ea", "#1f7a56"]
        plate: "#0f3a2b"
        edge: "#c8313f"
        ink: "#fbf6ea"
        dim: "#a9cdb9"
        glow: "#ffd75e"
        skyDim: "#cfe2ec"
        skyShade: Qt.alpha("#050d18", 0.85)
        padding: 15
        gap: 11
        clearing: 238
        words: ({
            music: Lang.tr("Christmas carols"),
            day: Lang.tr("The delivery round"),
            tasks: Lang.tr("Santa's list"),
            promethee: Lang.tr("Northern workshop"),
            level: Lang.tr("Elf level"),
            apps: Lang.tr("Today's presents"),
            crypto: Lang.tr("24 h round"),
            coins: Lang.tr("Santa's list"),
            portfolio: Lang.tr("Santa's sack")
        })
    }

    Override {
        slot: "kit.plate"

        Rectangle {
            id: parcel
            required property int place
            required property bool hot
            required property string title
            color: Style.skin.plate
            border.width: 3
            border.color: hot ? Style.alert : Style.skin.edge

            PixelScene {
                y: -6
                x: -3
                width: Math.floor(parent.width / 3) * 3 + 6
                height: parent.height + 6
                still: true
                vitals: theme.calm
                onDrawn: context => {
                    for (let y = 9; y < rows - 3; y += 6) {
                        for (let x = 6 + y % 4; x < columns - 5; x += 12)
                            paintPixels(context, x, y, 1, "#17503b");
                    }
                    for (let x = 0; x < columns; x++) {
                        const drip = scatter(Math.floor(x / 2) + parcel.place * 31);
                        const crest = x < 1 || x > columns - 2 ? 1 : 0;
                        paintBlock(context, x, crest, 1, 2 + Math.floor(drip * drip * 3), "#f4fafd");
                        paintBlock(context, x, crest + 2 + Math.floor(drip * drip * 3), 1, 1, "#a9c9da");
                    }
                }
            }
        }
    }

    Override {
        slot: "kit.meter"

        Canvas {
            id: cane
            required property real ratio
            required property color ink
            readonly property var look: [ratio, ink, width]
            antialiasing: false
            onLookChanged: requestPaint()
            onPaint: {
                const context = getContext("2d");
                const cells = Math.floor(width / 3);
                const sugared = Math.max(ratio > 0 ? 1 : 0, Math.round(ratio * cells));
                context.reset();
                for (let row = 0; row < 3; row++) {
                    for (let column = 0; column < cells; column++) {
                        const stripe = (column + row) % 6 < 3;
                        context.fillStyle = column < sugared ? stripe ? ink : "#fffaf0" : Qt.alpha(ink, stripe ? 0.24 : 0.12);
                        context.fillRect(column * 3, row * 3, 3, 3);
                    }
                }
            }
        }
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: north
            readonly property bool wooded: module === "machines"
            readonly property bool charted: module === "crypto"
            readonly property real plot: width / stations
            readonly property var chalets: wooded ? Array.from({ length: stations + 1 }, (unused, index) => index * plot) : [width * (charted ? 0.1 : 0.72)]
            horizon: wooded ? 336 : charted ? 154 : 190
            swing: wooded ? 12 : charted ? 92 : 24

            function driftAt(x) {
                return snap(surfaceAt(x) + (charted ? 0 : 6 * Math.sin(x * 0.02 + 1)));
            }

            PixelScene {
                anchors.fill: parent
                still: true
                vitals: north.vitals
                cue: north.outline
                onDrawn: context => {
                    const base = Math.round((north.horizon + north.swing / 2) / 3);
                    for (let y = 0; y < base; y++) {
                        for (let x = 0; x < columns; x += 2)
                            paintPixels(context, x, y, 2, blend("#070e20", stormy ? "#5a1f35" : "#1f5166", Math.floor(y / base * 7 + dither(x >> 1, y)) / 8));
                    }
                    paintStars(context, Math.round(columns / 3), 9, base * 0.6);
                    for (let x = 0; x < columns; x++) {
                        const fold = base * 0.3 + 5 * Math.sin(x * 0.045) + 3 * Math.sin(x * 0.11 + 2);
                        for (let step = 0; step < 16; step++) {
                            if ((1 - step / 16) * (0.5 + 0.4 * Math.sin(x * 0.4)) > dither(x, Math.round(fold) - step))
                                paintPixels(context, x, Math.round(fold) - step, 1, blend("#0d2030", faded(step > 9 ? "#8f7be0" : "#4fd6a0"), 0.5 - step * 0.018));
                        }
                    }
                    const moon = Qt.point(Math.round(columns * (north.stations > 1 ? 1 / north.stations : north.wooded ? 0.17 : 0.63)), north.wooded ? 28 : 38);
                    paintDisc(context, moon.x, moon.y, 13, blend("#0d2030", faded("#fff3c9"), 0.25));
                    paintDisc(context, moon.x, moon.y, 10, faded("#fff3c9"));
                    paintDisc(context, moon.x - 4, moon.y - 3, 2, faded("#e8d6a0"));
                    paintDisc(context, moon.x + 4, moon.y + 2, 1, faded("#e8d6a0"));
                    paintDisc(context, moon.x, moon.y + 6, 1, faded("#e8d6a0"));

                    const paintFir = (centre, foot, tall, needle, snowy) => {
                        for (let step = 0; step < tall; step++) {
                            const half = Math.round(step * 0.22 + step % 5 * 0.5);
                            paintBlock(context, centre - half, foot - tall + step, half * 2 + 1, 1, needle);
                            if (snowy && step % 5 === 4)
                                paintBlock(context, centre - half, foot - tall + step, Math.max(1, half), 1, faded("#dfeaf2"));
                        }
                    };
                    const farther = x => north.driftAt(x * 3) / 3;
                    for (let centre = 2; centre < columns; centre += 7)
                        paintFir(centre, farther(centre) + 4, 16 + Math.floor(scatter(centre) * 14), "#12303f", false);
                    for (let x = 0; x < columns; x++) {
                        const top = farther(x);
                        for (let y = top; y < rows; y++) {
                            const depth = north.wooded ? (y - top) / 90 : (y - top) / 44;
                            const shades = ["#ffffff", "#e3eef5", "#c3d8e5", "#93b4c9", "#5f879f", "#3a627a", "#24485d"];
                            const shade = y === top ? 0 : Math.min(6, 1 + Math.floor(depth * 3 + 0.5 * Math.sin(x * 0.06 + y * 0.05) + dither(x, y)));
                            paintPixels(context, x, y, 1, faded(shades[shade]));
                        }
                    }
                    for (let centre = 6; centre < columns; centre += 11 + Math.floor(scatter(centre) * 14)) {
                        if (north.chalets.some(chalet => Math.abs(chalet / 3 - centre) < 15) || north.wooded && Math.abs(wrap(centre * 3, north.plot) - north.plot / 2) < 100)
                            continue;
                        paintFir(centre, farther(centre) + 3, 11 + Math.floor(scatter(centre + 5) * 9), faded("#1f6248"), true);
                    }
                }
            }

            Repeater {
                model: north.chalets
                delegate: Item {
                    id: chalet
                    required property real modelData
                    x: north.snap(modelData - 30)
                    y: north.driftAt(modelData) - 30

                    Repeater {
                        model: north.awake ? 5 : 0
                        delegate: Rectangle {
                            required property int index
                            readonly property real rise: north.wrap(north.beat * 0.5 + index * 9, 45)
                            x: north.snap(43 + 5 * Math.sin(rise * 0.15) + rise * 0.2)
                            y: north.snap(-6 - rise)
                            width: rise > 22 ? 6 : 3
                            height: width
                            color: Qt.alpha("#dfeaf2", 0.6 - rise / 90)
                        }
                    }
                    PixelSprite {
                        pixelSize: 3
                        frames: theme.chaletFrames
                        inks: ({ "k": "#6b4a45", "w": "#f4fafd", "t": "#7a4630", "d": "#4d2a1d", "l": "#4d2a1d", "y": north.asleep ? "#3a4a52" : "#ffd75e" })
                    }
                }
            }

            Repeater {
                model: north.wooded ? Math.floor(north.width / 12) : 0
                delegate: Rectangle {
                    required property int index
                    readonly property real along: north.wrap(index * 12 / north.plot - 0.5, 1) * 2 - 1
                    readonly property bool knotted: index % 2 === 0
                    readonly property bool lit: north.awake && (Math.floor(north.beat * 0.14) + index) % 3 !== 0
                    x: index * 12
                    y: north.snap(150 + 72 * (1 - along * along))
                    width: knotted ? 6 : 12
                    height: knotted ? 6 : 3
                    color: knotted ? lit ? north.stormy ? Style.alert : theme.bulbs[(index / 2) % 4] : "#35564c" : "#1d4a3a"
                }
            }

            Item {
                id: team
                readonly property real flight: north.travel * 3.6 + north.width * 0.4 + 170
                readonly property real middle: north.crossing(flight, 340) + 90
                readonly property real altitude: north.wooded ? 78 : north.charted ? 96 : 141
                visible: north.awake
                x: north.snap(middle - 90)
                y: north.snap(altitude - (north.charted ? 9 : 27) * Math.sin(Math.max(0, Math.min(1, middle / north.width)) * Math.PI) + 3 * Math.sin(north.beat * 0.2))

                Repeater {
                    model: 16
                    delegate: Rectangle {
                        required property int index
                        x: -9 - index * 9
                        y: north.snap(24 + index * 0.9 + 6 * Math.sin(index * 1.9 + north.beat * 0.3))
                        width: (index + north.beat) % 5 ? 3 : 6
                        height: width
                        opacity: 1 - index / 18
                        color: index % 3 ? "#ffd75e" : "#ffffff"
                    }
                }
                Rectangle {
                    x: 42
                    y: 15
                    width: 114
                    height: 3
                    color: "#8a5a2c"
                }
                PixelSprite {
                    pixelSize: 3
                    frames: theme.sleighFrames
                    inks: ({ "r": "#e0293d", "w": "#ffffff", "s": "#f2c19c", "g": "#4f9f6b", "y": "#ffd75e", "m": "#a81f33" })
                }
                Repeater {
                    model: 3
                    delegate: PixelSprite {
                        required property int index
                        x: 48 + index * 36
                        y: 3
                        pixelSize: 3
                        interval: 260 + index * 20
                        frames: theme.reindeerFrames
                        inks: ({ "a": "#e8c99a", "b": "#a8713f", "w": "#f4e6d2", "n": index === 2 ? "#ff4040" : "#3a2418" })
                    }
                }
            }

            Repeater {
                model: Math.round(north.width / 11)
                delegate: Rectangle {
                    required property int index
                    readonly property int size: index % 4 ? 3 : 6
                    x: north.snap(north.wrap(index * 73 + 14 * Math.sin(north.beat * 0.05 + index), north.width))
                    y: north.snap(north.wrap(index * 59 + north.beat * (0.6 + index % 3 * 0.4) + north.travel, north.height))
                    width: size
                    height: size
                    color: index % 3 ? "#ffffff" : "#b9cfdb"
                }
            }
        }
    }

    Override {
        slot: "machines.popup"

        MachineStage {
            radius: 16

            MachineWorld {
                id: eve
                implicitHeight: 432
                readonly property var perches: [Qt.point(159, 246), Qt.point(120, 156), Qt.point(177, 126), Qt.point(105, 300)]

                PixelScene {
                    anchors.fill: parent
                    still: true
                    vitals: eve.vitals
                    onDrawn: context => {
                        const ground = rows - 30;
                        paintBlock(context, 48, ground - 6, 7, 12, faded("#6a4129"));
                        const tall = 86;
                        for (let step = 0; step < tall; step++) {
                            const tier = step % 21;
                            const half = Math.round(1 + step * 0.33 + tier * 0.55);
                            const y = ground - 6 - tall + step;
                            for (let x = -half; x <= half; x++) {
                                const shade = (x + half) / (half * 2 + 1);
                                const needle = shade > 0.68 + dither(x + 64, y) * 0.25 ? "#17523a" : (x * 3 + step * 5 + 900) % 7 < 2 ? "#3aa56b" : "#26784d";
                                paintPixels(context, 51 + x, y, 1, faded(needle));
                                if (tier > 18 && scatter(x * 3 + step) < 0.55)
                                    paintPixels(context, 51 + x, y, 1, faded("#eef6fa"));
                            }
                        }
                    }
                }
                PixelSprite {
                    x: 138
                    y: 42
                    pixelSize: 3
                    color: eve.asleep ? "#8a8f8c" : eve.beat % 16 < 8 ? "#ffd75e" : "#fff1b0"
                    frames: [["....#....", "....#....", "...###...", "#########", ".#######.", "..#####..", "..#####..", ".##...##.", ".#.....#."]]
                }
                Repeater {
                    model: 34
                    delegate: Rectangle {
                        required property int index
                        readonly property int tier: Math.floor(index / 9)
                        readonly property real along: index % 9 / 8 * 2 - 1
                        readonly property real reach: (16 + tier * 7) * 2.4
                        readonly property bool lit: !eve.asleep && (Math.floor(eve.beat * (0.1 + eve.vitals.agitation * 0.3)) + index) % 3 !== 0
                        x: Math.round((153 + along * reach) / 3) * 3
                        y: Math.round((120 + tier * 60 + 14 * (1 - along * along)) / 3) * 3
                        width: 6
                        height: 6
                        color: lit ? (eve.stormy ? Style.alert : theme.bulbs[index % 4]) : "#2f5a44"
                    }
                }
                Repeater {
                    model: [eve.lead, ...eve.others].slice(0, 4)
                    delegate: Item {
                        id: bauble
                        required property var modelData
                        required property int index
                        readonly property bool leading: index === 0
                        readonly property int size: leading ? 114 : 63
                        readonly property color paint: eve.asleep ? "#6d7a74" : modelData.warning ? "#e0293d" : ["#c8313f", "#3d7fd6", "#d99a1e", "#a24fc0"][index]
                        x: eve.perches[index].x - size / 2
                        y: eve.perches[index].y - size / 2
                        width: size
                        height: size
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: -6
                            width: 12
                            height: 9
                            color: "#e8c65a"
                        }
                        Rectangle {
                            anchors.fill: parent
                            radius: width / 2
                            color: bauble.paint
                            border.width: 3
                            border.color: Qt.darker(bauble.paint, 1.5)
                        }
                        Rectangle {
                            x: parent.width * 0.2
                            y: parent.width * 0.14
                            width: parent.width * 0.16
                            height: parent.width * 0.09
                            radius: height / 2
                            rotation: -35
                            color: "#aaffffff"
                        }
                        Column {
                            anchors.centerIn: parent
                            spacing: 1
                            KitLabel {
                                anchors.horizontalCenter: parent.horizontalCenter
                                font.pixelSize: 11
                                font.weight: Font.Bold
                                color: "#ffffff"
                                text: bauble.modelData.label
                            }
                            PixelText {
                                anchors.horizontalCenter: parent.horizontalCenter
                                pixelSize: bauble.leading ? 4 : 2
                                color: "#ffffff"
                                text: bauble.modelData.headline.value
                            }
                            KitLabel {
                                anchors.horizontalCenter: parent.horizontalCenter
                                font.pixelSize: 10
                                color: "#ffffff"
                                text: bauble.modelData.figures.length > 1 ? `/ ${bauble.modelData.figures[1]}` : bauble.modelData.headline.unit
                            }
                        }
                    }
                }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 12
                    spacing: 9
                    Repeater {
                        model: eve.disks.slice(0, 3)
                        delegate: Rectangle {
                            id: gift
                            required property var modelData
                            required property int index
                            width: 90
                            height: 60 + index % 2 * 9
                            anchors.bottom: parent.bottom
                            color: eve.asleep ? "#7d8a86" : modelData.warning ? "#e0293d" : ["#2f6fd0", "#c8313f", "#7a4fc0"][index]
                            Rectangle {
                                x: 39
                                width: 12
                                height: parent.height
                                color: "#ffd75e"
                                opacity: 0.55
                            }
                            Rectangle {
                                y: 6
                                width: parent.width
                                height: 6
                                color: "#ffd75e"
                                opacity: 0.55
                            }
                            PixelSprite {
                                anchors.horizontalCenter: parent.horizontalCenter
                                y: -12
                                pixelSize: 3
                                color: "#ffd75e"
                                frames: [["##...##", "#.#.#.#", ".#####.", "...#..."]]
                            }
                            Rectangle {
                                x: 5
                                y: parent.height - 41
                                width: 80
                                height: 35
                                color: "#fffaf0"
                                Rectangle {
                                    anchors.bottom: parent.bottom
                                    width: parent.width * gift.modelData.ratio
                                    height: 4
                                    color: gift.color
                                }
                                KitLabel {
                                    x: 5
                                    y: 1
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                    color: "#22332c"
                                    text: gift.modelData.label
                                }
                                KitLabel {
                                    x: 5
                                    y: 15
                                    font.pixelSize: 10
                                    color: "#22332c"
                                    text: gift.modelData.figures.join(" / ")
                                }
                            }
                        }
                    }
                }
                PixelText {
                    x: 15
                    y: 15
                    text: eve.machine.name
                    shade: Style.skin.skyShade
                }
                PixelText {
                    anchors.right: parent.right
                    anchors.rightMargin: 15
                    y: 15
                    color: Style.skin.skyDim
                    shade: Style.skin.skyShade
                    text: eve.asleep ? Lang.tr("asleep") : eve.machine.status
                }
            }
        }
    }

    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                if (lit) {
                    disc(context, 6, (distance, angle, x, y) => (x + y + time) % 4 === 0 && distance > 3 ? over("#ffd75e", 0.35) : null, centre, 5);
                    flame(context, centre, 8, 4, 8, ["#ff9a3c", "#ffe9a0"]);
                }
                paintBlock(context, 11, 8, 1, 1, "#3a2a20");
                for (let line = 0; line < 7; line++) {
                    for (let x = 0; x < 5; x++)
                        paintPixels(context, 9 + x, 9 + line, 1, (x + line) % 4 < 2 ? "#e23b46" : "#fbf6ea");
                }
                paintBlock(context, 4, 15, 15, 1, "#4fc47f");
                paintBlock(context, 3, 16, 17, 1, "#2f9a5c");
                paintBlock(context, 5, 17, 13, 1, "#4fc47f");
                for (const x of [5, 8, 14, 17])
                    paintPixels(context, x, 16, 1, "#ff5964");
            }
        }
    }

    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                const swing = Math.round(Math.sin(time * 0.12) * 1.4);
                paintBlock(context, centre + Math.round(swing / 2), 0, 1, 1, "#ffd75e");
                paintBlock(context, centre - 2 + swing, 1, 5, 2, "#ffd75e");
                disc(context, 7, (distance, angle, x, y) => distance > 6.4 ? "#94202b" : distance > 4.6 && angle > -2.7 && angle < -1.9 ? "#ffb9bd" : "#e23b46", centre + swing, 10);
                engrave(context, "#fff6dc", centre + swing, 10);
            }
        }
    }

    Override {
        slot: "bar.world"

        BarWorld {
            readonly property int snowline: lower.bottom - 6

            onSettled: context => {
                sprinkle(context, 30, 5, over(Style.text, 0.4), Style.text);
                const tall = Math.min(48, lower.height - 14);
                for (let line = 0; line < tall; line++) {
                    const tier = line % 12;
                    const half = Math.round(1 + line / tall * 9 + tier * 0.35);
                    paintPixels(context, centre - half, snowline - tall + line - 2, half * 2, tier > 9 ? "#1d6b45" : "#2f9a5f");
                    if (tier < 2 && line > 6)
                        paintPixels(context, centre - half, snowline - tall + line - 2, half, "#e6f4f4");
                }
                paintBlock(context, centre - 2, snowline - 2, 4, 4, "#6b4629");
                for (let x = 0; x < columns; x++)
                    paintBlock(context, x, snowline - Math.round(1.5 * Math.sin(x * 0.25)), 1, 14, "#e6f0f4");
                paintBlock(context, 2, snowline - 5, 7, 7, "#e0293d");
                paintBlock(context, 5, snowline - 5, 1, 7, "#ffd75e");
                paintBlock(context, 24, snowline - 4, 6, 6, "#5ab8ff");
                paintBlock(context, 26, snowline - 4, 2, 6, "#ffffff");
            }
            onDrawn: context => {
                const tall = Math.min(48, lower.height - 14);
                for (let index = 0; index < 16; index++) {
                    const line = 6 + Math.floor(scatter(index) * (tall - 8));
                    const half = line / tall * 8;
                    const lit = Math.floor(time / 6 + index) % 4;
                    paintBlock(context, centre + (scatter(index + 30) - 0.5) * half * 2 - 1, snowline - tall + line - 2, 2, 2, lit ? bulbs[index % 4] : "#ffffff");
                }
                paintSprite(context, ["...#...", "...#...", "#######", ".#####.", "..###..", ".##.##."], centre - 4, snowline - tall - 8, { "#": "#ffd75e" }, time % 12 < 6 ? "#ffffff" : "#ffd75e");
                for (const view of [upper, lower]) {
                    for (let x = 0; x < columns; x++) {
                        const sag = Math.round(3 * Math.sin(wrap(x, 16) / 16 * Math.PI));
                        paintPixels(context, x, view.top + sag, 1, "#2f9a5f");
                        if (x % 5 === 2)
                            paintBlock(context, x, view.top + sag + 1, 2, 3, Math.floor(time / 7 + x) % 3 ? bulbs[Math.floor(x / 5) % 4] : over(bulbs[Math.floor(x / 5) % 4], 0.35));
                    }
                }
                const span = columns + 44;
                const lead = Math.floor(wrap(time * 0.55, span)) - 12;
                const y = upper.middle - 6 + Math.round(3 * Math.sin(time * 0.08));
                const reindeer = reindeerFrames[Math.floor(time / 3) % reindeerFrames.length];
                stamp(context, reindeer, lead, y + 1, { "a": "#e8c99a", "b": "#a8713f", "w": "#f4e6d2", "n": "#ff4040" });
                stamp(context, sleighFrames[0], lead - 18, y, { "r": "#e0293d", "w": "#ffffff", "s": "#f2c19c", "g": "#4f9f6b", "y": "#ffd75e", "m": "#a81f33" });
                for (let index = 0; index < 44; index++) {
                    const flake = drop(index, 0.6);
                    paintBlock(context, Math.round(wrap(flake.x + 3 * Math.sin(time * 0.05 + index), columns)), flake.y, flake.grain > 0.8 ? 2 : 1, flake.grain > 0.8 ? 2 : 1, "#ffffff");
                }
            }
        }
    }

    Override {
        slot: "overview.realm"

        Quest {
            seed: 8
            lakes: 0.95
            deep: "#3f7da6"
            water: "#79b7d6"
            foam: "#ffffff"
            shore: "#cfe4ee"
            land: "#eef5f8"
            grove: "#dbe8ef"
            hill: "#ffffff"
            trail: "#c9b48f"
            plank: "#a5303c"
            flora: [{ art: Flora.pine, inks: { "h": "#ffffff", "g": "#3f8a63", "G": "#28664a", "t": "#5a3a22" } }, { art: Flora.pine, inks: { "h": "#ffffff", "g": "#e4f0f5", "G": "#3f8a63", "t": "#5a3a22" } }, { art: Flora.pine, inks: { "h": "#ffffff", "g": "#4f9a70", "G": "#2f7355", "t": "#5a3a22" } }, { art: Flora.rock, inks: { "h": "#ffffff", "g": "#b9c9d4", "G": "#8ea2b2" } }]
            landmarks: [{ art: theme.chaletFrames[0], inks: { "k": "#6b4a45", "w": "#ffffff", "t": "#7a4630", "d": "#4d2a1d", "l": "#4d2a1d", "y": "#ffd75e" }, many: 4 }]
            hero: theme.snowmanFrames
            heroInks: ({ "#": "#2b2f36", "w": "#ffffff", "e": "#22262c", "o": "#ff9a3c", "r": "#d8404b" })
            heroColor: "#2b2f36"
            flyer: theme.reindeerFrames
            flyerInks: ({ "a": "#7a5330", "b": "#a8713f", "w": "#f4e6d2", "n": "#ff4040" })
        }
    }

    scene: PixelScene {
        property real fallen: 0
        readonly property int ground: rows - 2 - Math.round(level * 5)

        function paintTree(context) {
            const base = ground - 2;
            paintBlock(context, 44, base, 3, 3, faded("#7a4f33"));
            for (let step = 0; step < 16; step++) {
                const half = 1 + Math.floor((step % 6) * 0.9 + step * 0.42);
                const y = base - 16 + step;
                for (let x = -half; x <= half; x++) {
                    const garland = (x * 2 + step * 3 + 60) % 9 === 0;
                    const blinking = Math.floor(time * (0.08 + agitation * 0.3) + x + step) % 3 !== 0;
                    const needle = (x + step) % 4 === 0 ? "#1f6b45" : "#2f8f5b";
                    const bulb = stormy ? tint : theme.bulbs[wrap(x + step, theme.bulbs.length)];
                    paintPixels(context, 45 + x, y, 1, garland && blinking && !asleep ? bulb : faded(needle));
                }
            }
            paintBlock(context, 44, base - 18, 3, 1, faded("#ffd75e"));
            paintBlock(context, 45, base - 19, 1, 3, faded("#ffd75e"));
        }

        function paintGift(context, x, breadth, height, paper) {
            paintBlock(context, x, ground - height, breadth, height, faded(paper));
            paintBlock(context, x + Math.floor(breadth / 2), ground - height, 1, height, faded("#ffd75e"));
            paintBlock(context, x + Math.floor(breadth / 2) - 1, ground - height - 1, 3, 1, faded("#ffd75e"));
        }

        function paintSnow(context) {
            for (let x = 0; x < columns; x++) {
                const top = ground + Math.round(Math.sin(x * 0.11) * 0.8);
                paintBlock(context, x, top, 1, rows - top, faded("#dfeaf2"));
            }
            const count = asleep ? 10 : 34;
            for (let index = 0; index < count; index++) {
                const y = wrap(scatter(index + 70) * rows + fallen * (0.5 + scatter(index) * 0.7), rows);
                const x = wrap(scatter(index + 20) * columns + Math.sin(fallen * 0.15 + index) * 3, columns);
                paintBlock(context, x, y, 1, 1, index % 3 ? "#ffffff" : "#9db4c2");
            }
        }

        onAdvanced: fallen += asleep ? 0.12 : 0.25 + agitation * 1.8
        onDrawn: context => {
            paintTree(context);
            paintGift(context, 56, 7, 5, "#d8404b");
            paintGift(context, 65, 5, 4, "#4f8fe0");
            paintSprite(context, snowmanFrames[0], 16, ground - 11, { "#": "#2b2f36", "w": faded("#eef4f8"), "e": "#22262c", "o": faded("#ff9a3c"), "r": faded("#d8404b") });
            paintSnow(context);
            if (asleep)
                paintSnore(context, 26, ground - 12);
        }
    }
}
