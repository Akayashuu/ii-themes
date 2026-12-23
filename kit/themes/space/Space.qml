import QtQuick
import qs.modules.kit.core
import qs.modules.kit.overview
import qs.modules.kit.machines

Theme {
    id: theme
    card: "#0b0a18"
    accent: "#9b8cff"
    text: "#e6e3f7"
    focalHeight: 115
    skyline: 0.78

    readonly property var rocketFrames: [
        [
            "..##...........",
            "..####.........",
            "...########r...",
            "..####ee####rr.",
            "..####ee####rrr",
            "...########r...",
            "..####.........",
            "..##..........."
        ]
    ]

    readonly property var calm: ({ awake: true, asleep: false, stormy: false, level: 0, agitation: 0 })
    readonly property color phosphor: "#6ff0c8"
    readonly property color crt: "#0a1512"
    readonly property color rim: "#4a4670"
    readonly property color hull: "#1c1a2e"
    readonly property var shuttleFrames: [
        [
            "..rrrr..................",
            "...rrrr.................",
            "....hhhhhhhhhhh.........",
            "gg.hwwwwwwwwwwwwwrr.....",
            "gggwwwwwwbcwwbcwwrrrr...",
            "gggwwwwwwbbwwbbwwprrrrr.",
            "gggsswwwwwwwwwwwwpprr...",
            "gg.ssssssssssssssppp....",
            "....sssssssssss.........",
            "...pppp.................",
            "..pppp.................."
        ]
    ]
    readonly property var astronautFrames: [
        [
            "..wwww..",
            ".wwvvvw.",
            ".wwvvcw.",
            "..wwww..",
            "tawwwww.",
            "tawwowww",
            "taswww.w",
            "..swsw..",
            "..sw.ww.",
            ".ggg.ggg"
        ],
        [
            "..wwww..",
            ".wwvvvw.",
            ".wwvvcw.",
            "..wwww.w",
            "tawwwwww",
            "tawwoww.",
            "taswww..",
            ".ssw.ww.",
            "gs....wg",
            "gg....gg"
        ]
    ]
    readonly property var outpostFrames: [
        [
            "..........r.........",
            "..........m.........",
            ".......wwwwww.......",
            ".....wwwwwwwwww.....",
            "....wwwwwwwwwwss....",
            "...wwyywwyywwyyss...",
            "...wwyywwyywwyyss...",
            "wwwwwwwwwwwwwwssssss",
            "wwyywwwwddddwwssyyss",
            "wwwwwwwwddddwwssssss"
        ],
        [
            "mrrrwwww",
            "mrrrwwww",
            "mrrrwwww",
            "mrrrwwww",
            "m.......",
            "m.......",
            "m.......",
            "m.......",
            "m......."
        ],
        [
            "ww..........r.",
            ".www.......m..",
            ".wwwww....m...",
            "..wwwwww.m....",
            "..wwwwwwww....",
            "...wwwwwwws...",
            "....sswwwws...",
            "......mm......",
            "......mm......",
            ".....mmmm.....",
            "....mm..mm...."
        ],
        [
            "......mm......",
            "....wwwwww....",
            "...wwyywyyw...",
            "...wwyywyyw...",
            "....ssssss....",
            "..oooooooooo..",
            "..oooooooooo..",
            "..m.oooooo.m..",
            ".m....gg....m.",
            "mm...gggg...mm"
        ]
    ]

    skin: Skin {
        plate: theme.crt
        edge: theme.rim
        ink: "#d9fff4"
        dim: "#7fb8a8"
        glow: theme.phosphor
        sky: "#ffffff"
        skyDim: "#c9c3ee"
        skyShade: Qt.alpha("#05040c", 0.85)
        padding: 14
        gap: 9
        clearing: 246
        words: ({
            music: Lang.tr("Waves"),
            day: Lang.tr("Orbit"),
            tasks: Lang.tr("Checklist"),
            promethee: Lang.tr("Logbook"),
            level: Lang.tr("Rank"),
            apps: Lang.tr("Today's cargo"),
            crypto: Lang.tr("24 h orbit"),
            coins: Lang.tr("Tracked bodies"),
            portfolio: Lang.tr("Cargo hold")
        })
    }

    Override {
        slot: "kit.plate"

        Rectangle {
            id: screen
            required property int place
            required property bool hot
            required property string title
            color: Style.skin.plate
            border.width: 3
            border.color: hot ? Style.alert : Style.skin.edge

            PixelScene {
                anchors.fill: parent
                still: true
                vitals: theme.calm
                onDrawn: context => {
                    for (let y = 2; y < rows - 1; y += 2)
                        paintBlock(context, 1, y, columns - 2, 1, "#0d1d18");
                    [[0, 0], [columns - 2, 0], [0, rows - 2], [columns - 2, rows - 2]].forEach(([x, y]) => {
                        paintBlock(context, x, y, 2, 2, "#6a64a0");
                        paintPixels(context, x, y, 1, "#aaa3e0");
                    });
                }
            }
        }
    }

    Override {
        slot: "kit.meter"

        Row {
            id: diodes
            required property real ratio
            required property color ink
            readonly property int count: Math.max(1, Math.floor((width + 3) / 9))
            readonly property int lit: Math.max(ratio > 0 ? 1 : 0, Math.round(ratio * count))
            spacing: 3

            Repeater {
                model: diodes.count
                delegate: Rectangle {
                    required property int index
                    readonly property bool on: index < diodes.lit
                    y: 1
                    width: 6
                    height: 6
                    color: on ? diodes.ink : Qt.alpha(diodes.ink, 0.18)

                    Rectangle {
                        visible: parent.on
                        width: 3
                        height: 3
                        color: Qt.lighter(diodes.ink, 1.35)
                    }
                }
            }
        }
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: orbit
            readonly property bool docked: module === "machines"
            readonly property bool charted: module === "crypto"
            readonly property real plot: width / stations
            readonly property int sill: vista ? height + 9 : module === "promethee" ? 231 : 243
            readonly property int ceiling: vista ? 0 : 36
            readonly property var planet: vista ? Qt.point(width * 0.74, height * 0.28) : docked ? Qt.point(stations > 1 ? plot : width * 0.88, 93) : charted ? Qt.point(width * 0.6, 117) : Qt.point(width * 0.76, 99)
            readonly property var outposts: docked ? Array.from({ length: stations * 2 }, (unused, index) => (index * 0.5 + 0.23) * plot) : [width * 0.8, width * 0.2]
            horizon: docked ? 214 : charted ? 156 : 188
            swing: docked ? 36 : charted ? 84 : 36

            function groundAt(x) {
                return snap(surfaceAt(x) + (charted ? 0 : 5 * Math.sin(x * 0.021 + 1) + 3 * Math.sin(x * 0.053)));
            }

            function hushedAt(x, y) {
                return charted ? y < 90 : !docked && x < 204 && y < 129;
            }

            PixelScene {
                width: parent.width
                height: orbit.sill
                still: true
                vitals: orbit.vitals
                onDrawn: context => {
                    const night = stormy ? "#2a0b1c" : "#080716";
                    const gases = stormy ? ["#5a1830", "#8a2438", "#c23a48"] : ["#2b2258", "#573088", "#a24a9a"];
                    for (let y = 0; y < rows; y++) {
                        for (let x = 0; x < columns; x++) {
                            const spine = rows * 0.42 + rows * 0.2 * Math.sin(x * 0.021 + 0.6) + 4 * Math.sin(x * 0.09);
                            const billow = 0.16 * Math.sin(x * 0.13 + y * 0.21) + 0.12 * Math.sin(x * 0.31 - y * 0.17) + 0.08 * Math.sin(y * 0.6 + x * 0.05);
                            const density = 1.05 - Math.abs(y - spine) / (rows * 0.3) + billow;
                            const shade = Math.min(3, Math.floor(density * 2.4 + dither(x, y) - 0.35));
                            paintPixels(context, x, y, 1, shade > 0 ? blend(night, faded(gases[shade - 1]), 0.62) : blend(night, faded("#16205a"), Math.floor(y / rows * 5 + dither(x, y)) / 9));
                        }
                    }
                    for (let index = 0; index < columns * 0.7; index++) {
                        const x = Math.floor(scatter(index + 3) * columns);
                        const y = Math.floor(scatter(index + 91) * rows);
                        const bright = scatter(index + 200);
                        if (orbit.hushedAt(x * 3, y * 3))
                            continue;
                        paintPixels(context, x, y, 1, blend(night, faded(index % 5 ? "#ffffff" : "#ffd9a8"), 0.3 + bright * 0.6));
                        if (bright > 0.94) {
                            paintPixels(context, x - 1, y, 3, faded("#d9d2ff"));
                            paintBlock(context, x, y - 1, 1, 3, faded("#ffffff"));
                        }
                    }
                }
            }

            Repeater {
                model: Math.round(orbit.width / 14)
                delegate: Rectangle {
                    required property int index
                    readonly property int nearness: 1 + index % 3
                    x: orbit.snap(orbit.wrap(index * 97 - orbit.travel * nearness * 1.6, orbit.width + 30) - 30)
                    y: orbit.snap(orbit.ceiling + 6 + index * 61 % (orbit.vista ? 300 : 150))
                    width: orbit.asleep ? 3 : 3 + orbit.snap(nearness * (1 + orbit.vitals.agitation * 14))
                    height: 3
                    visible: !orbit.hushedAt(x, y)
                    color: Qt.alpha("#e6e3f7", 0.18 + nearness * 0.2)
                }
            }

            PixelScene {
                anchors.fill: parent
                still: true
                vitals: orbit.vitals
                cue: orbit.outline
                onDrawn: context => {
                    const centre = Qt.point(Math.round(orbit.planet.x / 3), Math.round(orbit.planet.y / 3));
                    const radius = orbit.vista ? 36 : 15;
                    const scale = radius / 15;
                    const paintRing = front => {
                        for (let x = -Math.ceil(27 * scale); x <= 27 * scale; x++) {
                            for (let y = -Math.ceil(14 * scale); y <= 14 * scale; y++) {
                                const across = x * 0.94 - y * 0.34;
                                const along = (x * 0.34 + y * 0.94) * 3.6;
                                const reach = Math.sqrt(across * across + along * along) / scale;
                                if (reach < 18.5 || reach > 27 || reach > 22.4 && reach < 23.4 || along > 0 !== front)
                                    continue;
                                paintPixels(context, centre.x + x, centre.y + y, 1, faded(reach > 23 ? "#b98a6a" : reach > 20.5 ? "#ffd9a8" : "#e0a878"));
                            }
                        }
                    };
                    paintRing(false);
                    for (let y = -radius; y <= radius; y++) {
                        for (let x = -radius; x <= radius; x++) {
                            if (x * x + y * y > radius * radius + 5)
                                continue;
                            const band = Math.sin((y + x * 0.34) * 0.75 / scale) > 0.25;
                            const light = 0.72 - (x + y) / (radius * 2.2) + dither(x + 32, y + 32) * 0.3;
                            const shades = band ? ["#3d2a78", "#6a4ec0", "#a894ff", "#d9ceff"] : ["#33226a", "#5a3fae", "#8f78f0", "#c0b0ff"];
                            paintPixels(context, centre.x + x, centre.y + y, 1, faded(stormy ? blend(shades[Math.max(0, Math.min(3, Math.floor(light * 3)))], Style.alert, 0.45) : shades[Math.max(0, Math.min(3, Math.floor(light * 3)))]));
                        }
                    }
                    paintRing(true);

                    const deck = orbit.sill / 3;
                    for (let x = 0; x < columns; x++) {
                        const far = orbit.groundAt(x * 3) / 3 - 7 - 3 * Math.sin(x * 0.07 + 2) - 2 * Math.sin(x * 0.19);
                        for (let y = Math.round(far); y < deck; y++)
                            paintPixels(context, x, y, 1, faded(y < far + 1 ? "#6b62a0" : "#3a3466"));
                    }
                    const regolith = ["#f2efff", "#cbc6e6", "#a7a1cb", "#857eae", "#68608f", "#4f4874"];
                    for (let x = 0; x < columns; x++) {
                        const top = orbit.groundAt(x * 3) / 3;
                        for (let y = top; y < deck; y++) {
                            const depth = y === top ? 0 : 1 + (y - top) / (orbit.charted ? 9 : 5) + 0.5 * Math.sin(x * 0.11 + y * 0.3) + dither(x, y);
                            paintPixels(context, x, y, 1, faded(regolith[Math.max(0, Math.min(5, Math.floor(depth)))]));
                        }
                    }
                    for (let index = 0; index < columns / 9; index++) {
                        const x = Math.round((index + scatter(index + 4)) * 9);
                        const top = orbit.groundAt(x * 3) / 3;
                        const y = top + 3 + Math.floor(scatter(index + 40) * Math.max(1, deck - top - 5));
                        const breadth = 3 + Math.floor(scatter(index + 70) * 6);
                        if (y > deck - 2)
                            continue;
                        paintBlock(context, x, y - 1, breadth, 1, faded("#4f4874"));
                        paintBlock(context, x - 1, y, breadth + 2, 1, faded("#5b5384"));
                        paintBlock(context, x, y + 1, breadth, 1, faded("#e0dbf7"));
                    }

                    if (orbit.vista)
                        return;
                    const paintHull = (top, height) => {
                        paintBlock(context, 0, top, columns, height, theme.hull);
                        for (let x = 21; x < columns; x += 52)
                            paintBlock(context, x, top, 1, height, "#131122");
                    };
                    const lintel = orbit.ceiling / 3;
                    paintHull(0, lintel);
                    paintBlock(context, 0, lintel, columns, 1, "#6a64a0");
                    paintBlock(context, 0, lintel + 1, columns, 1, "#0b0a18");
                    for (let y = lintel + 1; y < deck; y++) {
                        const progress = (y - lintel) / (deck - lintel);
                        const post = Math.round(2 + 9 * Math.pow(Math.abs(progress * 2 - 1), 5));
                        [[0, post], [columns - post, columns - post - 1]].forEach(([from, brink]) => {
                            paintBlock(context, from, y, post, 1, theme.hull);
                            paintPixels(context, brink, y, 1, theme.rim);
                        });
                    }
                    paintHull(deck, rows - deck + 1);
                    paintBlock(context, 0, deck, columns, 1, "#8a83c8");
                    paintBlock(context, 0, deck + 1, columns, 1, theme.rim);
                    paintBlock(context, 0, rows - 1, columns, 1, theme.rim);
                    for (let x = 5; x < columns; x += 13)
                        paintPixels(context, x, deck + 1, 1, "#aaa3e0");
                }
            }

            Repeater {
                model: orbit.outposts
                delegate: PixelSprite {
                    required property real modelData
                    required property int index
                    x: orbit.snap(modelData - implicitWidth / 2)
                    y: orbit.groundAt(modelData) + 3 - implicitHeight
                    pixelSize: 3
                    frames: [theme.outpostFrames[index % theme.outpostFrames.length]]
                    inks: ({
                        "w": "#f1efff", "s": "#a7a1cb", "m": "#857eae", "d": "#3a3466", "g": "#4a4670", "o": "#ffb347",
                        "r": orbit.awake && Math.floor(orbit.beat / 8) % 2 ? "#ff5d6c" : "#8a3148",
                        "y": orbit.asleep ? "#3a3466" : "#ffe08a"
                    })
                }
            }

            PixelSprite {
                id: walker
                readonly property real path: orbit.crossing(orbit.travel * 1.1 + orbit.width * 0.46, 36)
                readonly property real hop: Math.abs(Math.sin(path / 11))
                x: orbit.snap(path)
                y: orbit.groundAt(path + 12) + 3 - implicitHeight - orbit.snap(orbit.asleep ? 0 : hop * 14)
                pixelSize: 3
                frames: [theme.astronautFrames[hop > 0.4 && orbit.awake ? 1 : 0]]
                inks: ({ "w": "#ffffff", "s": "#b8b2dc", "v": "#ffb347", "c": "#fff1b8", "a": "#857eae", "t": "#6b62a0", "o": "#ff5d6c", "g": "#4a4670" })
            }

            Repeater {
                model: orbit.stormy ? 4 : 0
                delegate: Item {
                    id: meteor
                    required property int index
                    readonly property real fall: orbit.wrap(orbit.beat * 4 + index * 71, 210)
                    x: orbit.snap(orbit.width * (index + 0.7) / 4 - fall)
                    y: orbit.snap(orbit.ceiling + 6 + fall * 0.7)
                    visible: y < orbit.groundAt(x)

                    Repeater {
                        model: 7
                        delegate: Rectangle {
                            required property int index
                            x: index * 6
                            y: -index * 3
                            width: index ? 6 : 9
                            height: index ? 3 : 6
                            color: ["#ffffff", "#fff1b8", "#ffd75e", "#ffb347", "#ff6a3d", "#c23a48", "#8a2438"][index]
                        }
                    }
                }
            }

            Item {
                id: shuttle
                visible: orbit.awake
                x: orbit.snap(orbit.crossing(orbit.travel * 4 + orbit.width * 0.3 + 150, 150) + 78)
                y: orbit.snap((orbit.vista ? orbit.height * 0.42 : orbit.docked ? 45 : orbit.charted ? 90 : 129) + 3 * Math.sin(orbit.beat * 0.12))

                Repeater {
                    model: 12 + Math.round(orbit.vitals.agitation * 6)
                    delegate: Rectangle {
                        required property int index
                        readonly property int girth: Math.max(1, 4 - Math.floor(index / 3) + (orbit.beat + index) % 2)
                        x: -6 - index * 6
                        y: 15 - orbit.snap(girth * 1.5)
                        width: 6
                        height: girth * 3
                        opacity: 1 - index / 19
                        color: index < 2 ? "#ffffff" : index < 5 ? "#fff1b8" : index < 8 ? "#ffb347" : "#ff6a3d"
                    }
                }
                PixelSprite {
                    pixelSize: 3
                    frames: theme.shuttleFrames
                    inks: ({ "h": "#ffffff", "w": "#d5dcea", "s": "#8c97b0", "b": "#2f8fd0", "c": "#a8ecff", "r": "#ff5d6c", "p": "#b8324a", "g": "#5b5384" })
                }
            }

            Repeater {
                model: orbit.vista ? 0 : Math.floor(orbit.width / 39)
                delegate: Rectangle {
                    required property int index
                    readonly property bool lit: orbit.awake && (Math.floor(orbit.beat / 5) + index * 7) % 11 < 6
                    x: 24 + index * 39
                    y: 30
                    width: 6
                    height: 3
                    color: lit ? orbit.stormy ? Style.alert : [theme.phosphor, "#ffd75e", "#ff5d6c"][index % 3] : "#3a3758"
                }
            }
        }
    }

    Override {
        slot: "machines.popup"

        MachineStage {
            radius: 18

            MachineWorld {
                id: cockpit
                implicitWidth: 330
                implicitHeight: 420
                readonly property color beam: stormy ? Style.alert : theme.phosphor

                PixelText {
                    x: 18
                    y: 9
                    text: cockpit.machine.name
                }
                PixelText {
                    anchors.right: parent.right
                    anchors.rightMargin: 18
                    y: 9
                    color: cockpit.asleep ? Style.alert : Style.accent
                    text: cockpit.asleep ? Lang.tr("lost") : cockpit.machine.status || Lang.tr("on course")
                }

                Item {
                    id: sight
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 78
                    width: 174
                    height: 96

                    Rectangle {
                        anchors.fill: parent
                        color: Qt.alpha("#05040c", 0.74)
                    }
                    Repeater {
                        model: 4
                        delegate: Item {
                            required property int index
                            x: index % 2 ? sight.width - 18 : 0
                            y: index > 1 ? sight.height - 18 : 0
                            Rectangle {
                                y: parent.index > 1 ? 15 : 0
                                width: 18
                                height: 3
                                color: cockpit.beam
                            }
                            Rectangle {
                                x: parent.index % 2 ? 15 : 0
                                width: 3
                                height: 18
                                color: cockpit.beam
                            }
                        }
                    }
                    PixelText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 18
                        pixelSize: 5
                        shade: "#99000000"
                        color: cockpit.tone(cockpit.lead, "#ffffff")
                        text: cockpit.lead.headline.value
                    }
                    KitLabel {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 66
                        font.pixelSize: 11
                        color: cockpit.beam
                        text: cockpit.asleep ? Lang.tr("signal lost") : `${cockpit.lead.headline.unit} ${cockpit.lead.caption}`
                    }
                }

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 258
                    spacing: 12
                    Repeater {
                        model: [cockpit.lead, ...cockpit.others]
                        delegate: Item {
                            id: dial
                            required property var modelData
                            width: 87
                            height: 84
                            PixelScene {
                                width: 87
                                height: 54
                                still: true
                                vitals: cockpit.vitals
                                readonly property real ratio: dial.modelData.ratio
                                onRatioChanged: requestPaint()
                                onDrawn: context => {
                                    const lit = Math.round(ratio * 24);
                                    for (let step = 0; step <= 24; step++) {
                                        const angle = Math.PI * (1 + step / 24);
                                        const heat = step > 20 ? Style.alert : step > 15 ? "#ffd75e" : theme.phosphor;
                                        for (let ring = 11; ring < 14; ring++)
                                            paintBlock(context, 14 + Math.cos(angle) * ring, 15 + Math.sin(angle) * ring, 1, 1, step <= lit && !asleep ? heat : "#3a3758");
                                    }
                                    const needle = Math.PI * (1 + ratio);
                                    for (let ring = 0; ring < 9; ring++)
                                        paintBlock(context, 14 + Math.cos(needle) * ring, 15 + Math.sin(needle) * ring, 1, 1, "#ffffff");
                                    paintBlock(context, 13, 14, 3, 3, "#ffffff");
                                }
                            }
                            Column {
                                anchors.horizontalCenter: parent.horizontalCenter
                                y: 54
                                KitLabel {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                    text: dial.modelData.label
                                }
                                KitLabel {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    font.pixelSize: 10
                                    color: cockpit.tone(dial.modelData, Style.neutral)
                                    text: dial.modelData.figures.join(" / ")
                                }
                            }
                        }
                    }
                }
                Row {
                    id: monitors
                    readonly property var feeds: cockpit.disks.length ? cockpit.disks.slice(0, 3) : [{ label: Lang.tr("Cargo hold"), figures: [Lang.tr("no signal")], ratio: 0, warning: false }]
                    x: 15
                    y: 350
                    spacing: 9
                    Repeater {
                        model: monitors.feeds
                        delegate: Rectangle {
                            id: monitor
                            required property var modelData
                            width: (cockpit.width - 30 - monitors.spacing * (monitors.feeds.length - 1)) / monitors.feeds.length
                            height: 57
                            color: theme.crt
                            border.width: 3
                            border.color: theme.rim
                            Meter {
                                x: 9
                                y: 8
                                width: parent.width - 18
                                ratio: monitor.modelData.ratio
                                ink: cockpit.tone(monitor.modelData, theme.phosphor)
                            }
                            KitLabel {
                                x: 9
                                y: 19
                                font.pixelSize: 11
                                color: "#c9fff0"
                                text: monitor.modelData.label
                            }
                            KitLabel {
                                x: 9
                                y: 34
                                font.pixelSize: 10
                                color: theme.phosphor
                                text: monitor.modelData.figures.join(" / ")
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
                const shake = lit && time % 4 < 2 ? 1 : 0;
                stamp(context, [
                    "....r....",
                    "...rrr...",
                    "...###...",
                    "..#####..",
                    "..#bbb#..",
                    "..#bbb#..",
                    "..#####..",
                    "..#####..",
                    ".r#####r.",
                    "rr#####rr",
                    "r..###..r"
                ], 7, lit ? shake : 5, { "#": "#e6ecff", "r": "#ff5f6d", "b": lit ? "#6fe3ff" : "#4a5a7a" });
                if (lit) {
                    const burn = 4 + time % 3;
                    for (let line = 0; line < burn; line++) {
                        const half = line < 2 ? 1 : 0;
                        paintBlock(context, 11 - half, 11 + shake + line, half * 2 + 1, 1, line < 2 ? "#fff3b0" : line < 4 ? "#ffb347" : "#ff5f3c");
                    }
                    for (let index = 0; index < 6; index++)
                        paintBlock(context, scatter(index) * 22, wrap(time * (0.7 + scatter(index + 4)) + index * 7, 20), 1, 2, over("#ffffff", 0.5));
                } else {
                    paintBlock(context, 4, 16, 15, 1, "#7b84a8");
                }
            }
        }
    }

    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                const ring = front => {
                    for (let step = 0; step < 80; step++) {
                        const angle = step / 80 * Math.PI * 2;
                        const gleam = wrap(angle - time * 0.12, Math.PI * 2) < 0.8;
                        if (Math.sin(angle) >= 0 === front)
                            paintPixels(context, centre + Math.round(10.4 * Math.cos(angle)), middle + 1 + Math.round(4.6 * Math.sin(angle) - Math.cos(angle) * 2), 1, gleam ? "#ffffff" : "#c4b5ff");
                    }
                };
                ring(false);
                disc(context, 7, (distance, angle, x, y) => x + y > 5 + dither(x + 8, y + 8) * 3 ? "#7a3f2a" : wrap(y + Math.round(Math.sin(x * 0.4 + time * 0.05)), 5) < 2 ? "#ffb87a" : "#f2935a", centre, middle - 1);
                ring(true);
                engrave(context, "#2a1030", centre, middle - 1);
            }
        }
    }

    Override {
        slot: "bar.world"

        BarWorld {
            onSettled: context => {
                const planet = lower.middle;
                const radius = Math.min(10, Math.floor(lower.height / 5));
                for (let y = -radius; y <= radius; y++) {
                    const half = Math.floor(Math.sqrt(radius * radius + radius * 0.6 - y * y));
                    paintPixels(context, centre - half, planet + y, half * 2 + 1, ["#e8a15a", "#f5c77e", "#d98a4e", "#f0b46a"][Math.floor((y + radius) / 3) % 4]);
                    paintPixels(context, centre + Math.floor(half * 0.4), planet + y, Math.ceil(half * 0.6) + 1, Qt.alpha("#3a1f4a", 0.4));
                }
                for (let x = -15; x <= 15; x++) {
                    const tilt = Math.round(x * -0.25);
                    if (Math.abs(x) > radius - 1 || tilt)
                        paintBlock(context, centre + x, planet + tilt + (Math.abs(x) < 10 ? 2 : Math.abs(x) < 14 ? 1 : 0), 1, 2, x % 5 ? "#d9ccff" : "#9b8cff");
                }
            }
            onDrawn: context => {
                for (let index = 0; index < 46; index++) {
                    const star = drop(index, 0.6 + (index % 3) * 0.7);
                    paintBlock(context, star.x, star.y, 1, index % 3 === 2 ? 3 : 1, index % 3 ? "#ffffff" : "#9b8cff");
                }
                const rocket = upright(rocketFrames[Math.floor(time / 2) % rocketFrames.length]);
                const x = centre - 4 + Math.round(5 * Math.sin(time * 0.04));
                const y = upper.middle - 10 + Math.round(4 * Math.sin(time * 0.07));
                paintSprite(context, rocket, x, y, { "#": "#d5dcea", "e": "#49c6ff", "r": "#ff5d6c" }, "#ffffff");
                for (let step = 0; step < 12; step++) {
                    const half = Math.max(0, Math.round(2.4 - step * 0.22 + Math.sin(time * 0.9 + step)));
                    paintPixels(context, x + 4 - half, y + rocket.length + step, half * 2, step < 3 ? "#fff1b8" : step < 7 ? "#ffb347" : "#ff5d6c");
                }
                const floating = astronautFrames[0];
                paintSprite(context, floating, Math.round(4 + 3 * Math.sin(time * 0.03)), lower.top + 5 + Math.round(3 * Math.sin(time * 0.045)), { "w": "#ffffff", "s": "#b8b2dc", "v": "#ffb347", "c": "#fff1b8", "a": "#857eae", "t": "#6b62a0", "o": "#ff5d6c", "g": "#4a4670" });
            }
        }
    }

    scene: PixelScene {
        property real travelled: 0
        readonly property int starCount: 34
        readonly property var nebula: [0.55, 0.36, 0.2].map(strength => blend(Style.card, tint, strength))
        readonly property var moon: Qt.point(74, 7)
        readonly property int moonRadius: 5

        function paintStarfield(context) {
            for (let index = 0; index < starCount; index++) {
                const layer = 1 + index % 3;
                const lane = columns + 8;
                const offset = scatter(index) * lane - travelled * layer * 0.4;
                const x = Math.floor(((offset % lane) + lane) % lane);
                const y = Math.floor(scatter(index + 50) * rows);
                const streak = 1 + Math.floor(agitation * layer * 2);
                paintPixels(context, x, y, streak, blend(Style.card, Style.text, 0.2 + layer * 0.22));
            }
        }

        function paintMoon(context) {
            for (let y = -moonRadius; y <= moonRadius; y++) {
                for (let x = -moonRadius; x <= moonRadius; x++) {
                    if (x * x + y * y > moonRadius * moonRadius + 2)
                        continue;
                    const light = 0.75 - (x + y) / (moonRadius * 2.6);
                    const strength = light > dither(x + 8, y + 8) ? 0.7 : 0.3;
                    paintPixels(context, moon.x + x, moon.y + y, 1, blend(Style.card, Style.neutral, strength));
                }
            }
        }

        function paintNebula(context) {
            const ceiling = rows * (0.95 - level * 0.6);
            for (let x = 0; x < columns; x++) {
                const drift = x + travelled * 0.5;
                const crest = ceiling + 2.4 * Math.sin(drift * 0.09) + 1.6 * Math.sin(drift * 0.23 + 1.7);
                for (let y = Math.max(0, Math.floor(crest)); y < rows; y++) {
                    const density = (y - crest) / rows * 2.6 + 0.12 * Math.sin(drift * 0.3 + y * 0.7);
                    const shade = Math.floor(density * 2 + dither(x, y));
                    if (shade > 0)
                        paintPixels(context, x, y, 1, nebula[Math.max(0, nebula.length - shade)]);
                }
            }
        }

        function paintRocket(context) {
            const rocket = rocketFrames[0];
            const x = Math.round(columns * 0.36);
            const y = Math.round(rows * 0.32 + Math.sin(time * (asleep ? 0.04 : 0.11)) * (asleep ? 1.5 : 2.5));
            if (awake) {
                const thrust = 3 + Math.round(agitation * 16) + time % 3;
                [[3, 0], [4, 0], [2, 3], [5, 3]].forEach(([line, shortening]) => {
                    for (let step = 0; step < thrust - shortening; step++) {
                        const heat = 1 - step / thrust;
                        if (heat > dither(step + time, line) * 0.8)
                            paintPixels(context, x + 1 - step, y + line, 1, heat > 0.65 ? "#fff1b8" : heat > 0.35 ? "#ffb347" : "#ff6a3d");
                    }
                });
            }
            paintSprite(context, rocket, x, y, { "#": "#b8c3d6", "e": asleep ? "#2b3040" : "#49c6ff", "r": "#ff5d6c" }, "#eef3fa");
            if (asleep)
                paintSnore(context, x + 17, y);
        }

        onAdvanced: travelled += asleep ? 0.05 : 0.4 + agitation * 3
        onDrawn: context => {
            paintStarfield(context);
            paintMoon(context);
            paintNebula(context);
            paintRocket(context);
        }
    }

    Override {
        slot: "overview.realm"

        Orbit {
            id: system
            tracers: ["#6ff0c8", "#9b8cff", "#ffcf70"]
            heart: Component {
                Globe {
                    girth: 44 * system.unit
                    lift: system.eye
                    night: "#0b0a18"
                    haze: "#5a45b8"
                    sea: "#3a63c9"
                    land: "#58c98f"
                    light: "#f4f1ff"
                    band: "#d79a6a"
                }
            }
        }
    }
}
