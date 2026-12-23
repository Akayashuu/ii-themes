import QtQuick
import qs.modules.kit.core
import qs.modules.kit.machines
import qs.modules.kit.overview

Theme {
    id: theme
    card: "#170f0a"
    accent: "#ff8205"
    text: "#fff0c3"
    skyline: 0.68

    readonly property var mistralFrames: [
        [
            "#...#",
            "##.##",
            "#####",
            "#.#.#",
            "#...#"
        ]
    ]

    readonly property var stripes: ["#ffd800", "#ffaf00", "#ff8205", "#fa500f", "#e10500"]
    readonly property var dyes: ({ "1": "#ffd800", "2": "#ffaf00", "3": "#ff8205", "4": "#fa500f", "5": "#e10500", "d": "#33170b", "w": "#ffe9a8" })
    readonly property var monogram: ["1...1", "22.22", "33333", "4.4.4", "5...5"]
    readonly property var millFrames: [
        [
            "......d......",
            "......d......",
            "......d......",
            "......d......",
            ".....ddd.....",
            "dddddddddddd.",
            ".....ddd.....",
            "....ddddd....",
            "....d.d.d....",
            "....ddddd....",
            "....ddwdd....",
            "...ddddddd...",
            "...ddddddd...",
            "...dddwddd...",
            "..ddddwdddd.."
        ],
        [
            ".............",
            "..d.......d..",
            "...d.....d...",
            "....d...d....",
            ".....ddd.....",
            ".....ddd.....",
            ".....ddd.....",
            "....ddddd....",
            "...ddddddd...",
            "..d.ddddd.d..",
            "....ddwdd....",
            "...ddddddd...",
            "...ddddddd...",
            "...dddwddd...",
            "..ddddwdddd.."
        ]
    ]

    skin: Skin {
        frame: theme.stripes
        plate: Qt.alpha("#170f0a", 0.94)
        edge: "#5c2a10"
        ink: "#fff0c3"
        dim: "#cfa46f"
        glow: "#ffaf00"
        sky: "#fff6da"
        skyDim: "#ffd79a"
        skyShade: Qt.alpha("#2a0a02", 0.85)
        padding: 13
        clearing: 238
        words: ({
            music: Lang.tr("Winning wind"),
            day: Lang.tr("The wind is turning"),
            tasks: Lang.tr("To do"),
            promethee: Lang.tr("Wind at your back"),
            level: Lang.tr("Wind strength"),
            apps: Lang.tr("Today's gusts"),
            crypto: Lang.tr("24 h squall"),
            coins: Lang.tr("Weathervanes"),
            portfolio: Lang.tr("Harvest")
        })
    }

    Override {
        slot: "kit.plate"

        Rectangle {
            id: banner
            required property int place
            required property bool hot
            required property string title
            color: Style.skin.plate
            border.width: 1
            border.color: hot ? Style.alert : Style.skin.edge

            Repeater {
                model: 5
                delegate: Rectangle {
                    required property int index
                    readonly property real share: Math.ceil(banner.width / 15) * 3
                    x: index * share
                    width: Math.min(share, banner.width - x)
                    height: 4
                    color: banner.hot ? Style.alert : theme.stripes[index]
                }
            }
        }
    }

    Override {
        slot: "kit.meter"

        Row {
            id: gust
            required property real ratio
            required property color ink
            readonly property int count: Math.max(1, Math.floor(width / 9))
            readonly property int lit: Math.max(ratio > 0 ? 1 : 0, Math.round(ratio * count))
            readonly property bool blazing: Qt.colorEqual(ink, Style.skin.glow)

            Repeater {
                model: gust.count
                delegate: Rectangle {
                    required property int index
                    width: 9
                    height: 9
                    color: index >= gust.lit ? Qt.alpha(gust.ink, 0.13 + index % 2 * 0.05) : gust.blazing ? theme.stripes[Math.floor(index * 5 / gust.count)] : Qt.darker(gust.ink, 1 + index % 2 * 0.12)
                }
            }
        }
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: provence
            readonly property bool charted: module === "crypto"
            readonly property int plain: vista ? snap(height - 60) : module === "machines" ? 168 : Style.skin.clearing + (charted ? 8 : -6)
            readonly property int masthead: module === "machines" ? 36 : charted ? 84 : 126
            readonly property real drift: travel * 3.4
            horizon: module === "machines" ? 138 : charted ? 150 : 190
            swing: module === "machines" ? vista ? 66 : 42 : charted ? 96 : 30

            function hillAt(x) {
                return snap(surfaceAt(x) + (charted ? 0 : 9 * Math.sin(x * 0.021 + 1)), 6);
            }

            PixelScene {
                anchors.fill: parent
                still: true
                vitals: provence.vitals
                cue: provence.outline
                onDrawn: context => {
                    const base = provence.plain / 3;
                    const weathered = ink => faded(stormy ? blend(ink, "#a30022", 0.55) : ink);
                    const sky = ["#1c0f0a", "#3a130a", "#66190a", "#9c220a", "#d23a08", "#fa6a0a", "#ff9a05", "#ffc21a"].map(weathered);
                    const starts = [0, 0.2, 0.36, 0.5, 0.62, 0.73, 0.83, 0.92];
                    for (let y = 0; y < base; y += 2) {
                        for (let x = 0; x < columns; x += 4) {
                            const height = y / base + (dither(x >> 2, y >> 1) - 0.5) * 0.12;
                            paintBlock(context, x, y, 4, 2, sky[Math.max(0, starts.filter(start => start <= height).length - 1)]);
                        }
                    }
                    const sun = Qt.point(Math.round(columns * (provence.stations > 1 ? 1 / provence.stations : 0.7)), Math.round(base - (provence.charted ? 34 : 17)));
                    paintDisc(context, sun.x, sun.y, 17, weathered("#ffc21a"));
                    paintDisc(context, sun.x, sun.y, 14, weathered("#ffe777"));
                    paintDisc(context, sun.x, sun.y, 10, weathered("#fff6c9"));

                    const ventoux = columns * 0.3;
                    for (let x = 0; x < columns; x += 2) {
                        const top = Math.round(base - 8 - 24 * Math.exp(-Math.pow((x - ventoux) / 34, 2)) - 13 * Math.exp(-Math.pow((x - columns * 0.8) / 40, 2)) + 2 * scatter(x));
                        paintBlock(context, x, top, 2, base - top, weathered("#b8380c"));
                        if (Math.abs(x - ventoux) < 15)
                            paintBlock(context, x, top, 2, 2, weathered("#ffd08a"));
                    }
                    for (let x = 0; x < columns; x += 2) {
                        const top = provence.hillAt(x * 3) / 3;
                        paintBlock(context, x, top, 2, base + 4 - top, weathered("#5e200c"));
                        paintBlock(context, x, top, 2, 1, weathered("#ff9a05"));
                        for (let y = top + 3; y < base; y += 5)
                            paintBlock(context, x, y + (x >> 1) % 2, 1, 1, weathered("#7f2f10"));
                    }
                    for (let x = 5; x < columns; x += 9 + Math.floor(scatter(x) * 26)) {
                        const foot = provence.hillAt(x * 3) / 3 + 3;
                        const tall = 8 + Math.floor(scatter(x + 9) * 7);
                        for (let step = 0; step < tall; step++) {
                            const breadth = step < 2 ? 1 : step > tall - 3 ? 1 : 3;
                            paintBlock(context, x + Math.round((step / tall - 1) * -3) - (breadth >> 1), foot - tall + step, breadth, 1, weathered("#2b1009"));
                        }
                    }
                    for (let y = base; y < rows; y++) {
                        const depth = y - base;
                        paintPixels(context, 0, y, columns, blend(Style.card, weathered("#5e200c"), Math.max(0, 0.75 - depth * 0.05)));
                    }
                    for (let x = 1; x < columns; x += 3) {
                        const tall = 1 + Math.floor(scatter(x) * 3);
                        paintBlock(context, x, base + 1 - tall, 1, tall, weathered(scatter(x + 4) < 0.5 ? "#a55bd0" : "#7a3fae"));
                        paintBlock(context, x + 1, base, 1, 1, weathered("#3d1b3a"));
                    }
                }
            }

            PixelScene {
                width: parent.width
                height: provence.plain
                vitals: provence.vitals
                onDrawn: context => {
                    const gusts = asleep ? 0 : Math.round(columns / 16 * (0.6 + level));
                    for (let index = 0; index < gusts; index++) {
                        const length = 6 + Math.floor(scatter(index + 3) * 20);
                        const x = Math.floor(wrap(scatter(index) * columns * 3 + provence.travel * (1 + scatter(index + 8) * 1.4), columns + 44)) - 34;
                        const y = 3 + Math.floor(scatter(index + 40) * (rows - 12));
                        const ink = Qt.alpha(theme.stripes[index % 3], y * 3 < provence.masthead ? 0.22 : 0.55);
                        const curl = index % 3;
                        paintPixels(context, x, y, length, ink);
                        if (curl === 0)
                            [[length, -1], [length + 1, -2], [length, -3], [length - 1, -3], [length - 2, -2]].forEach(([right, up]) => paintPixels(context, x + right, y + up, 1, ink));
                        else
                            paintPixels(context, x + length, y + Math.round(Math.sin(provence.travel * 0.2 + index)), 4, ink);
                    }
                }
            }

            PixelSprite {
                readonly property real plot: provence.width * 0.62
                pixelSize: 3
                interval: 520 - 380 * provence.vitals.agitation
                frames: provence.asleep ? theme.millFrames.slice(1) : theme.millFrames
                inks: theme.dyes
                x: provence.snap(plot)
                y: provence.hillAt(plot + 18) - 39
            }

            Item {
                id: kite
                readonly property real gust: provence.asleep ? provence.width * 0.4 : provence.crossing(provence.drift, 150)
                visible: provence.awake
                x: provence.snap(gust + 90)
                y: provence.snap((provence.module === "promethee" ? 141 : provence.charted ? 93 : 54) + 9 * Math.sin(provence.travel * 0.09))

                PixelSprite {
                    pixelSize: 6
                    inks: theme.dyes
                    frames: [theme.monogram]
                }
                Repeater {
                    model: 14
                    delegate: Rectangle {
                        required property int index
                        x: -6 - index * 6
                        y: provence.snap(27 + 4 * Math.sin(provence.travel * 0.3 - index * 0.6) + index * 0.6)
                        width: 6
                        height: index % 4 ? 3 : 9
                        color: theme.stripes[Math.floor(index / 3)]
                    }
                }
            }

            PixelSprite {
                pixelSize: 3
                x: provence.snap(provence.asleep ? provence.width / 3 : provence.crossing(provence.travel * 1.7 + 90, 60))
                y: provence.hillAt(x + 18) - height
                interval: 330
                color: "#1d0c07"
                inks: ({ "e": "#ffd800" })
                frames: provence.asleep ? PixelArt.sleepingCat : PixelArt.cat.slice(0, 2)
            }
        }
    }

    Override {
        slot: "machines.popup"

        MachineStage {
            radius: 0

            MachineWorld {
                id: flag
                implicitHeight: 408
                readonly property int hoist: 183
                readonly property real stripe: (height - hoist - 9) / Math.max(1, readings.length)

                PixelText {
                    x: 15
                    y: 15
                    shade: Style.skin.skyShade
                    text: flag.machine.name
                }
                PixelText {
                    anchors.right: parent.right
                    anchors.rightMargin: 15
                    y: 15
                    color: Style.skin.skyDim
                    shade: Style.skin.skyShade
                    text: flag.asleep ? Lang.tr("dead calm") : flag.machine.status
                }

                Repeater {
                    model: flag.readings
                    delegate: Item {
                        id: band
                        required property var modelData
                        required property int index
                        readonly property color dye: flag.asleep ? Style.muted : flag.tone(modelData, theme.stripes[Math.min(4, Math.floor(index * 5 / flag.readings.length))])
                        readonly property int thickness: Math.floor((Math.min(flag.stripe, 48) - 6) / 6) * 6
                        x: 15
                        y: flag.hoist + index * flag.stripe
                        width: flag.width - 30
                        height: thickness

                        Rectangle {
                            anchors.fill: parent
                            color: Tones.blend(Style.card, band.dye, 0.22)
                        }
                        Repeater {
                            model: Math.max(0, band.thickness / 6)
                            delegate: Rectangle {
                                required property int index
                                readonly property int flutter: flag.asleep ? 0 : 6 * Math.round(1.4 * Math.sin(index * 0.9 + flag.beat * 0.16 + band.index))
                                y: index * 6
                                height: 6
                                width: Math.max(0, Math.min(band.width, Math.round(band.modelData.ratio * band.width / 6) * 6 + flutter))
                                color: band.dye
                            }
                        }
                        Rectangle {
                            anchors.fill: label
                            anchors.margins: -5
                            anchors.bottomMargin: -3
                            color: band.dye
                        }
                        PixelText {
                            id: label
                            x: 9
                            anchors.verticalCenter: parent.verticalCenter
                            color: band.dye.hslLightness < 0.5 ? "#fff0c3" : "#241309"
                            text: band.modelData.label
                        }
                        Rectangle {
                            anchors.fill: value
                            anchors.margins: -5
                            anchors.bottomMargin: -3
                            color: "#170f0a"
                        }
                        PixelText {
                            id: value
                            anchors.right: parent.right
                            anchors.rightMargin: 9
                            anchors.verticalCenter: parent.verticalCenter
                            color: flag.tone(band.modelData, "#fff0c3")
                            text: band.modelData.summary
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
                const letter = ["##...##", "###.###", "#######", "##.#.##", "##...##"];
                letter.forEach((row, line) => {
                    for (let column = 0; column < 7; column++) {
                        if (row[column] === "#")
                            paintBlock(context, column * 3, 1 + line * 3, 3, 3, stripes[lit ? wrap(line - Math.floor(time / 6), 5) : line]);
                    }
                });
            }
        }
    }

    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                for (let line = 0; line < 17; line++) {
                    const inset = line === 0 || line === 16 ? 2 : line === 1 || line === 15 ? 1 : 0;
                    for (let x = inset; x < 19 - inset; x++)
                        paintPixels(context, 2 + x, 1 + line, 1, stripes[Math.min(4, Math.floor(line / 3.4 + (dither(x, line) - 0.5) * 0.7 + 0.2 * Math.sin(x * 0.5 + time * 0.2)))] ?? stripes[0]);
                }
                engrave(context, "#1a0c04");
            }
        }
    }

    Override {
        slot: "bar.world"

        BarWorld {
            onSettled: context => {
                const inks = ["#ffd800", "#ffaf00", "#ff8205", "#fa500f", "#e10500"];
                for (let y = lower.top - 4; y < lower.bottom + 4; y++) {
                    const share = (y - lower.top) / lower.height * 5;
                    for (let x = 0; x < columns; x++)
                        paintPixels(context, x, y, 1, inks[Math.max(0, Math.min(4, Math.floor(share - 0.5 + dither(x, y))))]);
                }
                paintDisc(context, 9, lower.top + Math.round(lower.height * 0.35), 5, "#fff6c8");
                for (let x = 0; x < columns; x++) {
                    const hill = 7 + Math.round(3 * Math.sin(x * 0.17 + 1));
                    paintBlock(context, x, lower.bottom - hill, 1, hill + 4, "#33170b");
                }
            }
            onDrawn: context => {
                const size = 4;
                const left = centre - 10;
                const top = upper.middle - 10;
                monogram.forEach((row, line) => {
                    for (let column = 0; column < 5; column++) {
                        if (row[column] === ".")
                            continue;
                        const wave = Math.round(1.6 * Math.sin(column * 0.9 - time * 0.14));
                        paintBlock(context, left + column * size, top + line * size + wave, size, size, dyes[row[column]]);
                    }
                });
                const mill = millFrames[Math.floor(time / (stormy ? 1 : 3)) % millFrames.length];
                paintSprite(context, mill, 15, lower.bottom - 24, { "d": "#33170b", "w": "#ffd800" });
                for (let index = 0; index < 14; index++) {
                    const gust = drop(index, 0);
                    const x = Math.floor(wrap(gust.x + drift * (0.5 + gust.grain), columns + 12)) - 12;
                    paintPixels(context, x, gust.y + Math.round(Math.sin(x * 0.3)), 4 + Math.floor(gust.grain * 7), over("#ffd800", 0.5));
                }
            }
        }
    }

    Override {
        slot: "overview.realm"

        Circuit {
            board: "#2a130a"
            copper: "#c25a14"
            pulses: theme.stripes
            mascot: theme.mistralFrames
            mascotInks: theme.dyes
            mascotColor: "#ff8205"
            silkscreen: "MISTRAL 8X7B"
        }
    }

    scene: PixelScene {
        property real blown: 0
        readonly property var stripes: ["#ffd800", "#ffaf00", "#ff8205", "#fa500f", "#e10500"]

        function paintWind(context) {
            const gusts = asleep ? 0 : 5 + Math.round(level * 20);
            for (let index = 0; index < gusts; index++) {
                const length = 4 + Math.floor(scatter(index + 3) * 9);
                const x = Math.floor(wrap(scatter(index) * 110 + blown * (0.6 + scatter(index + 8)), columns + 20)) - 14;
                const y = Math.floor(scatter(index + 40) * (rows - 3));
                const curl = Math.round(Math.sin(blown * 0.1 + index));
                const ink = blend(Style.card, stormy ? tint : stripes[index % 5], 0.42);
                paintPixels(context, x, y, length, ink);
                paintPixels(context, x + length, y + curl, 2, ink);
            }
        }

        function paintMonogram(context) {
            mistralFrames[0].forEach((row, line) => {
                const sway = asleep ? 0 : Math.round(Math.sin(time * 0.18 + line * 0.8) * (0.6 + agitation * 2));
                for (let column = 0; column < row.length; column++) {
                    if (row[column] === "#")
                        paintBlock(context, 30 + column * 5 + sway, 3 + line * 4, 5, 4, faded(stripes[line]));
                }
            });
        }

        function paintCat(context) {
            const cat = asleep ? PixelArt.sleepingCat[0] : PixelArt.cat[time % 46 < 3 ? 2 : Math.floor(time / 7) % 2];
            paintSprite(context, cat, 68, rows - 2 - cat.length, { "#": "#33241b", "e": "#ffd800" }, faded("#ff8205"));
            if (asleep)
                paintSnore(context, 82, rows - 12);
        }

        onAdvanced: blown += 0.6 + agitation * 4
        onDrawn: context => {
            paintWind(context);
            paintMonogram(context);
            stripes.forEach((ink, index) => paintBlock(context, index * columns / 5, rows - 2, columns / 5 + 1, 1, faded(ink)));
            paintCat(context);
        }
    }
}
