import QtQuick
import qs.modules.kit.core
import qs.modules.kit.overview
import qs.modules.kit.machines

Theme {
    id: theme
    card: "#0b1230"
    accent: "#ff8ad1"
    text: "#eef0ff"
    focalHeight: 182

    readonly property var flyingCatFrames: [
        [
            "...........#..#",
            ".########..####",
            ".#p##p###.#e#e#",
            "###########oo##",
            ".#p###p########",
            ".########......",
            ".#.#...#.#....."
        ],
        [
            "...........#..#",
            "#########..####",
            ".#p##p###.#e#e#",
            ".##########oo##",
            ".#p###p########",
            ".########......",
            "#.#...#.#......"
        ]
    ]

    readonly property var bands: ["#ff5f6d", "#ff9f43", "#ffe14f", "#62d66b", "#4fa8ff", "#a06bff"]
    readonly property var embers: ["#ff5f6d", "#ff4458", "#e8364c", "#cc2a42", "#ab2039", "#8a1830"]
    readonly property var calm: ({ awake: true, asleep: false, stormy: false, level: 0, agitation: 0 })
    readonly property var pastryFrames: [
        [
            "..cccccccccccccc..",
            ".cppppppppppppppc.",
            "cpprppppprpppppppc",
            "cppppppppppppprppc",
            "cppppprppppppppppc",
            "cpppppppppprpppppc",
            "cprppppppppppppppc",
            "cpppppprpppppprppc",
            "cppprppppppprppppc",
            "cppppppprppppppppc",
            ".cpppppppppppprpc.",
            "..cccccccccccccc.."
        ]
    ]
    readonly property var faceFrames: [
        [
            ".gg.......gg.",
            ".gggg...gggg.",
            ".ggggggggggg.",
            "ggggggggggggg",
            "ggwegggggwegg",
            "ggeeggeggeegg",
            "googegegegoog",
            "ggggeeeeegggg",
            ".ggggggggggg."
        ],
        [
            ".............",
            ".gg.......gg.",
            ".gggg...gggg.",
            "ggggggggggggg",
            "ggggggggggggg",
            "ggeeggeggeegg",
            "googegegegoog",
            "ggggeeeeegggg",
            ".ggggggggggg."
        ]
    ]
    readonly property var limbFrames: [
        [
            "........................",
            "........................",
            "........................",
            "........................",
            "gg......................",
            "gggg....................",
            "..gggg..................",
            "...ggg..................",
            "........................",
            "........................",
            "........................",
            ".....ggg........ggg.....",
            ".....ggg..ggg...ggg.ggg.",
            ".....gg...gg....gg..gg.."
        ],
        [
            "........................",
            "........................",
            "........................",
            "........................",
            "........................",
            "........................",
            "..gggg..................",
            "gggggg..................",
            "gg......................",
            "........................",
            "........................",
            "......ggg........ggg....",
            "...ggg.ggg....ggg.ggg...",
            "...gg...gg....gg...gg..."
        ]
    ]

    component Racer: Item {
        id: racer
        property bool dozing: false
        property int stride: 240
        readonly property var fur: ({
            g: dozing ? "#7c8094" : "#a9adc4",
            c: dozing ? "#8f8a86" : "#f2c48d",
            p: dozing ? "#9a9db0" : "#ff8ad1",
            r: dozing ? "#8a8da0" : "#e23c93",
            e: "#1b1f33",
            w: "#ffffff",
            o: "#ff9fbd"
        })
        required property var limbs
        required property var pastry
        required property var faces
        width: 87
        height: 45

        PixelSprite {
            pixelSize: 3
            interval: racer.stride
            inks: racer.fur
            frames: racer.dozing ? racer.limbs.slice(0, 1) : racer.limbs
        }
        PixelSprite {
            x: 12
            pixelSize: 3
            inks: racer.fur
            frames: racer.pastry
        }
        PixelSprite {
            x: 48
            y: 12
            pixelSize: 3
            interval: racer.stride * 2
            inks: racer.fur
            frames: racer.dozing ? racer.faces.slice(1) : racer.faces.slice(0, 1)
        }
    }

    skin: Skin {
        frame: theme.bands
        plate: "#37163f"
        edge: "#e8b27a"
        ink: "#fff0fa"
        dim: "#d9b3dc"
        glow: "#ff9fdc"
        skyDim: "#cfd4ff"
        skyShade: Qt.alpha("#0a0824", 0.85)
        radius: 9
        padding: 15
        clearing: 238
        words: ({
            music: "Nyan nyan",
            day: Lang.tr("The rainbow"),
            tasks: Lang.tr("To do"),
            promethee: Lang.tr("Long run"),
            level: Lang.tr("Speed"),
            apps: Lang.tr("Flavours of the day"),
            crypto: Lang.tr("24 h rainbow"),
            coins: Lang.tr("Sugar sprinkles"),
            portfolio: Lang.tr("Lunch box")
        })
    }

    Override {
        slot: "kit.plate"

        Rectangle {
            id: tart
            required property int place
            required property bool hot
            required property string title
            color: hot ? Style.alert : Style.skin.edge
            radius: Style.skin.radius
            border.width: 2
            border.color: Qt.darker(color, 1.35)

            Rectangle {
                anchors.fill: parent
                anchors.margins: 6
                radius: 4
                color: Style.skin.plate
                border.width: 2
                border.color: "#ff8ad1"
            }
            PixelScene {
                anchors.fill: parent
                still: true
                vitals: theme.calm
                onDrawn: context => {
                    for (let index = 0; index < columns / 4; index++) {
                        const along = Math.floor(scatter(index + tart.place * 17) * (columns - 8)) + 3;
                        paintPixels(context, along, index % 2 ? 2 : rows - 3, 2, theme.bands[index % 6]);
                    }
                }
            }
        }
    }

    Override {
        slot: "kit.meter"

        Row {
            id: spectrum
            required property real ratio
            required property color ink
            readonly property int count: Math.max(1, Math.floor(width / 3))
            readonly property int lit: Math.max(ratio > 0 ? 1 : 0, Math.round(ratio * count))
            readonly property bool prismatic: Qt.colorEqual(ink, Style.skin.glow)

            Repeater {
                model: spectrum.count
                delegate: Rectangle {
                    required property int index
                    readonly property color dye: spectrum.prismatic ? theme.bands[Math.floor(index * 6 / spectrum.count)] : spectrum.ink
                    y: Math.floor(index / 4) % 2 * 3
                    width: 3
                    height: 6
                    color: index < spectrum.lit ? dye : Qt.alpha(dye, 0.2)
                }
            }
        }
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: dream
            readonly property bool charted: module === "crypto"
            readonly property real nose: crossing(travel * 6 + width * 0.6, 90) + 24
            horizon: module === "machines" ? 88 : charted ? 148 : 176
            swing: module === "machines" ? 18 : charted ? 88 : 18

            function laneAt(x) {
                return snap(surfaceAt(x) + (charted ? 0 : 9 * Math.sin(x * 0.024)));
            }

            PixelScene {
                anchors.fill: parent
                still: true
                vitals: dream.vitals
                cue: dream.outline
                onDrawn: context => {
                    const dusk = ["#0a0f2c", "#121640", "#1f1c58", "#2c2064", "#39266c", "#462c74"].map(ink => faded(stormy ? blend(ink, "#7a1030", 0.4) : ink));
                    for (let y = 0; y < rows; y++) {
                        for (let x = 0; x < columns; x += 2)
                            paintPixels(context, x, y, 2, dusk[Math.min(5, Math.floor(y / rows * 5.4 + dither(x >> 1, y)))]);
                    }
                    paintStars(context, Math.round(columns / 3), 13, rows * 0.7);
                    ["#8a4b9c", "#a05fa8", "#b978b4"].forEach((ink, layer) => {
                        const foam = faded(blend("#33246e", ink, (dream.module === "machines" ? 0.12 : 0.5) + layer * 0.1));
                        for (let x = -4; x < columns + 8; x += 8) {
                            const puff = 4 + Math.floor(scatter(x + layer * 40) * 6);
                            const top = rows - 15 + layer * 6 - Math.round(4 * Math.sin(x * 0.05 + layer * 2));
                            paintDisc(context, x + layer * 3, top + puff, puff, foam);
                            paintBlock(context, x + layer * 3 - 6, top + puff, 14, rows, foam);
                        }
                    });
                }
            }

            Repeater {
                model: Math.round(dream.width / 36)
                delegate: PixelSprite {
                    required property int index
                    x: dream.snap(dream.crossing(index * 83 - dream.travel * (1 + index % 3) * 1.4, 24))
                    y: dream.snap(index * 131 % 207)
                    pixelSize: 3
                    interval: 330 + index % 5 * 40
                    color: index % 3 ? "#ffffff" : "#ffd6f0"
                    opacity: 0.35 + index % 3 * 0.2
                    frames: [
                        [".....", ".....", "..#..", ".....", "....."],
                        [".....", "..#..", ".#.#.", "..#..", "....."],
                        ["..#..", ".....", "#...#", ".....", "..#.."],
                        [".....", ".....", ".....", ".....", "....."]
                    ]
                }
            }

            PixelScene {
                id: rainbow
                readonly property real crest: dream.horizon - dream.swing / 2 - 15
                y: dream.snap(crest)
                width: parent.width
                height: dream.snap(dream.swing + 78)
                vitals: dream.vitals
                onDrawn: context => {
                    const dyes = stormy ? theme.embers : theme.bands;
                    const front = asleep ? 0 : dream.nose / 3;
                    for (let x = 0; x < columns; x++) {
                        const wave = Math.floor((x + time) / 6) % 2;
                        const top = Math.round((dream.laneAt(x * 3) - y) / 3) + wave;
                        const vigour = x < front ? 1 - 0.65 * Math.pow((front - x) / columns, 3) : 0.25;
                        dyes.forEach((dye, index) => paintBlock(context, x, top + index * 2, 1, 2, Qt.alpha(faded(dye), vigour)));
                    }
                }
            }

            Racer {
                readonly property real seat: dream.asleep ? dream.width * 0.5 - 40 : dream.nose - 18
                limbs: theme.limbFrames
                pastry: theme.pastryFrames
                faces: theme.faceFrames
                dozing: dream.asleep
                stride: 300 - 180 * dream.vitals.agitation
                x: dream.snap(seat)
                y: dream.laneAt(Math.max(0, Math.min(dream.width, seat + 18))) + (dream.beat >> 2) % 2 * 3
            }
        }
    }

    Override {
        slot: "machines.popup"

        MachineStage {
            radius: 16

            MachineWorld {
                id: race
                implicitHeight: 462
                readonly property int start: 183
                readonly property real lane: Math.min(58, (height - start - 6) / Math.max(1, readings.length))
                readonly property string dyes: "roygbv"

                function trail(length, phase) {
                    const wave = column => (Math.floor(column / 5) + phase) % 2;
                    return Array.from({ length: 7 }, (_, row) => Array.from({ length }, (_, column) => dyes[row - wave(column)] ?? ".").join(""));
                }

                function dyed(inks) {
                    return inks.reduce((palette, ink, index) => Object.assign(palette, { [dyes[index]]: ink }), {});
                }

                PixelText {
                    x: 15
                    y: 15
                    shade: Style.skin.skyShade
                    text: race.machine.name
                }
                PixelText {
                    anchors.right: parent.right
                    anchors.rightMargin: 15
                    y: 15
                    color: Style.skin.skyDim
                    shade: Style.skin.skyShade
                    text: race.asleep ? Lang.tr("napping") : race.machine.status
                }

                Row {
                    x: 15
                    y: 138
                    spacing: 8
                    PixelText {
                        pixelSize: 5
                        color: race.tone(race.lead, "#ffffff")
                        shade: "#a06bff"
                        text: race.lead.headline.value
                    }
                    KitLabel {
                        y: 22
                        color: Style.skin.skyDim
                        text: race.asleep ? Lang.tr("cosmic nap") : `${race.lead.headline.unit} ${race.lead.caption}`
                    }
                }

                Repeater {
                    model: race.readings
                    delegate: Item {
                        id: runner
                        required property var modelData
                        required property int index
                        readonly property int cells: Math.max(1, Math.round(modelData.ratio * (width - 45) / 3))
                        readonly property int hop: race.asleep ? 0 : Math.round(Math.sin(race.beat * 0.25 + index * 1.7)) * 3
                        x: 15
                        y: race.start + index * race.lane
                        width: race.width - 30
                        height: race.lane

                        Rectangle {
                            y: 28
                            width: parent.width
                            height: 1
                            color: Qt.alpha("#ffffff", 0.18)
                        }
                        PixelSprite {
                            visible: !race.asleep
                            pixelSize: 3
                            y: 3 + runner.hop
                            interval: 540 - 300 * race.vitals.agitation
                            frames: [race.trail(runner.cells + 2, 0), race.trail(runner.cells + 2, 1)]
                            inks: race.dyed(runner.modelData.warning ? theme.embers : theme.bands)
                        }
                        PixelSprite {
                            pixelSize: 3
                            x: runner.cells * 3
                            y: runner.hop + 3
                            color: race.asleep ? "#7c8094" : "#d6d9e8"
                            inks: ({ "p": race.asleep ? "#9a9db0" : "#ff8ad1", "e": "#1b1f33", "o": "#ffb3c8" })
                            frames: race.asleep ? theme.flyingCatFrames.slice(0, 1) : theme.flyingCatFrames
                        }
                        KitLabel {
                            y: 29
                            font.pixelSize: 11
                            font.weight: Font.Bold
                            text: runner.modelData.label
                        }
                        KitLabel {
                            anchors.right: parent.right
                            y: 29
                            font.pixelSize: 11
                            color: race.tone(runner.modelData, Style.skin.skyDim)
                            text: runner.modelData.summary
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
                const wave = lit ? Math.floor(time / 3) : 0;
                for (let radius = 10; radius > 4; radius--) {
                    for (let x = -radius; x <= radius; x++) {
                        const tall = Math.round(Math.sqrt(radius * radius + 2 - x * x));
                        paintBlock(context, centre + x, 13 - tall, 1, tall, lit ? bands[wrap(10 - radius + wave, 6)] : over(bands[10 - radius], 0.55));
                    }
                }
                for (let x = -4; x <= 4; x++)
                    paintBlock(context, centre + x, 13 - Math.round(Math.sqrt(18 - x * x)), 1, Math.round(Math.sqrt(18 - x * x)), ground);
                for (const x of [0, 14]) {
                    paintBlock(context, x + 2, 12, 5, 1, "#ffffff");
                    paintBlock(context, x + 1, 13, 7, 3, "#ffffff");
                    paintBlock(context, x + 2, 16, 5, 1, "#e6d6f2");
                }
                if (lit)
                    stamp(context, ["..#..", ".###.", "#####", ".###.", ".#.#."], centre - 2, 8 + (time % 10 < 5 ? 0 : 1), { "#": "#ffe14f" });
            }
        }
    }

    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                disc(context, 9, (distance, angle) => distance > 7.9 ? "#c98a4b" : distance > 5.9 ? bands[Math.floor(wrap(angle + time * 0.1, Math.PI * 2) / (Math.PI * 2) * 6)] : "#ffd3ec");
                engrave(context, "#8a2f7a");
            }
        }
    }

    Override {
        slot: "bar.world"

        BarWorld {
            readonly property int perch: upper.middle - 4

            onSettled: context => sprinkle(context, 40, 5, over("#ffffff", 0.45), "#ffffff")
            onDrawn: context => {
                for (let index = 0; index < 16; index++) {
                    const star = drop(index, 1.6);
                    const bright = Math.floor(time / 3 + index) % 3;
                    paintPixels(context, star.x, star.y, 1, "#ffffff");
                    if (bright === 0) {
                        paintPixels(context, star.x - 2, star.y, 5, "#ffffff");
                        paintBlock(context, star.x, star.y - 2, 1, 5, "#ffffff");
                    }
                }
                const sway = Math.round(3 * Math.sin(time * 0.07));
                for (let y = perch + 5; y < rows; y += 4) {
                    const shift = Math.round(3 * Math.sin(time * 0.07 - (y - perch) * 0.03)) + (Math.floor(y / 4 + time / 3) % 2);
                    bands.forEach((ink, index) => paintBlock(context, centre - 9 + index * 3 + shift, y, 3, 4, ink));
                }
                const stride = Math.floor(time / 3) % 2;
                const fur = { g: "#a9adc4", c: "#f2c48d", p: "#ff8ad1", r: "#e23c93", e: "#1b1f33", w: "#ffffff", o: "#ff9fbd" };
                for (const x of [centre - 8, centre + 4])
                    paintBlock(context, x + sway, perch + 9 + (x > centre ? stride : 1 - stride), 4, 5, "#a9adc4");
                paintSprite(context, pastryFrames[0], centre - 9 + sway, perch - 1, fur);
                paintSprite(context, faceFrames[time % 40 < 3 ? 1 : 0], centre - 7 + sway, perch - 8 + stride, fur);
            }
        }
    }

    scene: PixelScene {
        property real flown: 0
        readonly property int nose: 34 + Math.round(level * 30)

        function paintTrail(context) {
            for (let x = 0; x < nose; x++) {
                const wave = Math.floor((x + Math.floor(flown)) / 5) % 2;
                const fading = x / nose + 0.25;
                if (fading < dither(x + Math.floor(flown), 1))
                    continue;
                theme.bands.forEach((ink, index) => paintPixels(context, x, 9 + index + wave, 1, stormy ? blend(Style.card, tint, 1 - index * 0.12) : ink));
            }
        }

        onAdvanced: flown += asleep ? 0 : 0.5 + agitation * 3
        onDrawn: context => {
            paintStars(context, 30, 13, rows, flown);
            if (!asleep)
                paintTrail(context);
            const cat = flyingCatFrames[asleep ? 0 : Math.floor(flown / 4) % 2];
            const x = asleep ? 36 : nose - 2;
            const y = 8 + (asleep ? 0 : Math.floor(flown / 5) % 2);
            paintSprite(context, cat, x, y, { "#": faded("#a9adc4"), "p": faded("#ff8ad1"), "e": asleep ? "#7c8094" : "#1b1f33", "o": faded("#ffb3c8") }, faded("#d6d9e8"));
            if (asleep)
                paintSnore(context, x + 16, y - 1);
        }
    }

    Override {
        slot: "overview.realm"

        Orbit {
            id: carousel
            tracers: theme.bands
            heart: Component {
                Globe {
                    girth: 44 * carousel.unit
                    lift: carousel.eye
                    prism: 1
                    night: "#0b1230"
                    haze: "#8a5ad0"
                    light: "#ffffff"
                }
            }
        }
    }
}
