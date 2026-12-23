import QtQuick
import qs.modules.kit.core
import qs.modules.kit.machines
import qs.modules.kit.overview

Theme {
    id: theme
    card: "#17111a"
    accent: "#ff9ebb"
    text: "#f9ecf1"
    focalHeight: 120
    outlook: "promethee"
    alert: "#d42a40"
    positive: "#26824a"

    readonly property color paper: "#f2e6d0"
    readonly property color sumi: "#2a2233"
    readonly property color wood: "#7a3b2c"
    readonly property color vermilion: "#d9303f"

    readonly property var toriiFrames: [
        [
            "###############",
            ".#############.",
            "...#.......#...",
            "..###########..",
            "...#.......#...",
            "...#.......#...",
            "...#.......#...",
            "...#.......#..."
        ]
    ]

    readonly property var craneFrames: [
        [
            "...kk.............",
            "....kll...........",
            ".....llll.........",
            "......lllww.......",
            "k.wwwwwwwwwwkkkwrb",
            ".kkkwwwwwww.......",
            "..................",
            "..................",
            ".................."
        ],
        [
            "..................",
            "..................",
            "..................",
            "..................",
            "k.wwwwwwwwwwkkkwrb",
            ".kkkwwwwwww.......",
            ".....lllww........",
            "....klll..........",
            "...kk............."
        ]
    ]
    readonly property var junk: [
        ".....ssss......",
        ".....mmmmm.....",
        ".....ssssss....",
        ".....mmmmmm....",
        ".....ssssss....",
        ".....m.........",
        "m....m.......mm",
        "mmmmmmmmmmmmmm.",
        ".mmmmmmmmmmmm.."
    ]
    readonly property var blossom: [
        "...###...",
        "...###...",
        ".##.#.##.",
        "####o####",
        ".##ooo##.",
        "...#o#...",
        "..##.##..",
        ".###.###.",
        "..#...#.."
    ]

    skin: Skin {
        frame: ["#b3263c", "#e88a9a"]
        dusk: Qt.alpha("#cdbfa8", 0.72)
        plate: "#fffaf0"
        edge: theme.wood
        ink: theme.sumi
        dim: "#76645d"
        glow: "#b3263c"
        sky: theme.sumi
        skyDim: "#5d4d58"
        skyShade: Qt.alpha(theme.paper, 0.9)
        padding: 14
        clearing: 234
        words: ({
            music: Lang.tr("Karaoke"),
            day: Lang.tr("The day"),
            tasks: Lang.tr("To do"),
            promethee: Lang.tr("Zen workshop"),
            level: "Dan",
            apps: Lang.tr("Today's prints"),
            crypto: Lang.tr("Edo market"),
            coins: Lang.tr("Price of rice"),
            portfolio: Lang.tr("Koban chest")
        })
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: edo
            readonly property bool measured: module === "machines"
            readonly property bool trading: module === "crypto"
            readonly property real shore: snap(vista ? height * 0.74 : measured ? height - 48 : Style.skin.clearing - 27)
            readonly property real sunset: snap(measured ? width / stations - (stations > 1 ? 0 : 66) : width * (trading ? 0.6 : 0.8))
            readonly property int disc: vista ? Math.round(height / 24) : measured ? stations > 1 ? 27 : 21 : trading ? 14 : 18
            readonly property real dawn: vista ? snap(sunset - height * 0.17) : sunset
            readonly property real noon: vista ? snap(shore - height * 0.34) : measured ? 141 : trading ? 87 : 99
            horizon: trading ? 162 : shore - 27
            swing: trading ? 66 : 0

            PixelScene {
                anchors.fill: parent
                still: true
                vitals: edo.vitals
                cue: edo.outline
                onDrawn: context => {
                    paintPaper(context);
                    paintDisc(context, edo.dawn / 3, edo.noon / 3, edo.disc, pigment(stormy ? "#ff2b3f" : theme.vermilion));
                    if (edo.trading)
                        paintRange(context);
                    else
                        paintFuji(context);
                    paintMist(context);
                    paintWaves(context);
                }

                function pigment(ink) {
                    if (!asleep)
                        return ink;
                    const tone = Qt.color(ink);
                    return blend("#6d665f", theme.paper, tone.r * 0.3 + tone.g * 0.6 + tone.b * 0.1);
                }

                function paintPaper(context) {
                    const sky = stormy ? "#f6d3bd" : theme.paper;
                    paintBlock(context, 0, 0, columns, rows, sky);
                    for (let y = 0; y < 26; y++) {
                        for (let x = 0; x < columns; x++) {
                            if (dither(x, y) < 0.55 - y / 26 * 0.6)
                                paintPixels(context, x, y, 1, pigment(stormy ? "#eeb5a0" : "#dfd9cf"));
                        }
                    }
                    for (let grain = 0; grain < columns * 3; grain++)
                        paintPixels(context, Math.floor(scatter(grain) * columns), Math.floor(scatter(grain + 900) * rows), 1 + grain % 3, blend(sky, "#b99b6b", 0.2));
                }

                function paintFuji(context) {
                    const foot = edo.shore / 3 - (edo.measured ? 32 : 0);
                    const peak = edo.vista ? Math.round(foot - rows * 0.38) : edo.measured ? 47 : 39;
                    const breadth = edo.vista ? rows * 0.36 : edo.measured ? 66 : 48;
                    for (let y = peak; y < foot; y++) {
                        const descent = (y - peak) / (foot - peak);
                        const half = 5 + Math.pow(descent, 1.35) * breadth;
                        for (let x = -Math.round(half); x <= half; x++) {
                            const snow = descent < 0.16 + level * 0.18 + Math.abs(Math.sin(x * 0.5)) * 0.16;
                            const shaded = x / half + dither(x + 128, y) * 0.5 > 0.35;
                            paintPixels(context, edo.sunset / 3 + x, y, 1, pigment(snow ? shaded ? "#d3d5e2" : "#fffaf2" : shaded ? "#2f3c66" : "#45568c"));
                        }
                    }
                    if (edo.measured)
                        paintHills(context, foot);
                }

                function paintHills(context, foot) {
                    for (let x = 0; x < columns; x++) {
                        const far = Math.round(foot - 5 - 3 * Math.sin(x * 0.07) - 2 * Math.sin(x * 0.19 + 1));
                        const near = Math.round(foot + 9 - 4 * Math.sin(x * 0.045 + 2) - 2 * Math.sin(x * 0.16));
                        for (let y = far; y < edo.shore / 3; y++) {
                            const depth = (y - (y < near ? far : near)) / 22;
                            const thin = depth > dither(x, y);
                            paintPixels(context, x, y, 1, thin ? blend(theme.paper, pigment("#7f8fb5"), 0.3) : pigment(y < near ? "#7f8fb5" : "#5a6fa0"));
                        }
                    }
                }

                function paintRange(context) {
                    for (let x = 0; x < columns; x++) {
                        const far = Math.round(edo.surfaceAt(x * 3) / 3 - 6 - 3 * Math.sin(x * 0.11 + 1) - 2 * Math.sin(x * 0.31));
                        const crest = Math.round(edo.surfaceAt(x * 3) / 3);
                        const slope = edo.surfaceAt(x * 3 + 6) - edo.surfaceAt(x * 3 - 6);
                        const cap = Math.max(1, Math.round((52 - crest) * 0.7 + Math.abs(Math.sin(x * 0.6)) * 3));
                        paintBlock(context, x, far, 1, Math.max(0, crest - far), pigment("#a9b2cb"));
                        for (let y = crest; y < edo.shore / 3; y++) {
                            const shaded = slope * 0.1 + dither(x, y) > 0.62;
                            paintPixels(context, x, y, 1, pigment(y < crest + cap ? shaded ? "#d3d5e2" : "#fffaf2" : shaded ? "#2f3c66" : "#45568c"));
                        }
                        paintPixels(context, x, crest, 1, pigment("#2a2f52"));
                    }
                }

                function paintMist(context) {
                    const waterline = edo.shore / 3;
                    for (let band = 0; band < 5; band++) {
                        const breadth = columns * (0.25 + scatter(band + 3) * 0.3);
                        const x = scatter(band + 21) * (columns - breadth);
                        paintBlock(context, x, waterline - 3 - band * 3, breadth, 1, pigment("#f6ecda"));
                        paintBlock(context, x + 5, waterline - 4 - band * 3, breadth * 0.6, 1, pigment("#f6ecda"));
                    }
                }

                function paintWaves(context) {
                    for (let line = 0, crest = edo.shore / 3; crest < rows + 8; line++, crest += 5) {
                        for (let x = 0; x < columns; x++) {
                            const place = wrap(x + line % 2 * 8, 16) - 7.5;
                            for (let ring = 0; ring < 3; ring++) {
                                const radius = 8 - ring * 2.6;
                                if (Math.abs(place) < radius)
                                    paintBlock(context, x, crest + 8 - Math.round(Math.sqrt(radius * radius - place * place)), 1, 12, pigment(ring % 2 ? theme.paper : "#2f5d8c"));
                            }
                        }
                    }
                }
            }

            PixelSprite {
                visible: edo.module === "promethee"
                x: edo.snap(edo.width * 0.13)
                y: edo.shore - 42
                pixelSize: 6
                color: edo.asleep ? "#8b8478" : theme.vermilion
                frames: theme.toriiFrames
            }

            PixelSprite {
                pixelSize: 3
                x: edo.snap(edo.crossing(edo.travel * 1.1 + edo.width * (edo.measured ? 0.18 : 0.47), implicitWidth))
                y: edo.shore - 21 + (edo.beat % 20 < 10 ? 0 : 3)
                inks: ({ "s": "#e9ae3f", "m": theme.wood })
                frames: [theme.junk]
            }

            PixelSprite {
                visible: !edo.asleep
                pixelSize: 3
                interval: 360
                x: edo.snap(edo.crossing(edo.travel * 2.3 + edo.width * (edo.measured ? 0.55 : 0.86), implicitWidth))
                y: edo.snap((edo.measured ? 180 : edo.trading ? 93 : 138) + 6 * Math.sin(edo.beat * 0.06))
                inks: ({ "w": "#ffffff", "l": "#8d9dc6", "k": theme.sumi, "r": theme.vermilion, "b": "#c9973f" })
                frames: theme.craneFrames
            }

            Repeater {
                model: edo.asleep ? 0 : Math.round(edo.width / 26)
                delegate: Rectangle {
                    required property int index
                    readonly property real drift: edo.travel * (1.4 + index % 4 * 0.5)
                    x: edo.wrap(index * 71 - drift, edo.width + 12) - 6
                    y: edo.wrap(index * 47 + drift * 0.7, edo.height)
                    width: 6
                    height: 3
                    rotation: index * 40 + edo.beat * 4
                    color: index % 3 ? "#f08ca8" : "#f9b4c8"
                }
            }
        }
    }

    Override {
        slot: "kit.plate"

        Rectangle {
            id: scroll
            required property int place
            required property bool hot
            required property string title
            color: hot ? "#ffe3dc" : Style.skin.plate
            border.width: 1
            border.color: "#cdb893"

            Repeater {
                model: 2
                delegate: Rectangle {
                    required property int index
                    x: -3
                    y: index ? scroll.height - 4 : -1
                    width: scroll.width + 6
                    height: 5
                    color: scroll.hot ? Style.alert : theme.wood

                    Rectangle {
                        x: 3
                        y: 1
                        width: parent.width - 6
                        height: 1
                        color: Qt.alpha("#ffffff", 0.3)
                    }
                }
            }
        }
    }

    Override {
        slot: "kit.meter"

        PixelSprite {
            id: branch
            required property real ratio
            required property color ink
            readonly property int count: Math.max(1, Math.floor((width + 3) / 12))
            readonly property int bloomed: ratio > 0 ? Math.max(1, Math.round(ratio * count)) : 0
            pixelSize: 1
            color: ink
            inks: ({ "o": "#f0b84a", "p": "#e3cfc0" })
            frames: [theme.blossom.map(row => Array.from({ length: count }, (unused, index) => index < bloomed ? row : row.replace(/[#o]/g, "p")).join("..."))]
        }
    }

    Override {
        slot: "machines.popup"

        MachineStage {
            radius: 4

            MachineWorld {
                id: estampe
                implicitHeight: 420
                readonly property bool eastward: Settings.values.layout !== "rows" && place % 2 === 1
                readonly property color seal: asleep ? "#a59b8d" : stormy ? "#ff2b3f" : theme.vermilion
                readonly property var kanji: ({ ram: "記憶", swap: "交換", cpu: "演算", disk: "円盤" })

                Column {
                    x: estampe.eastward ? estampe.width - width - 15 : 15
                    y: 48
                    width: 180
                    spacing: 6

                    PixelText {
                        x: estampe.eastward ? parent.width - width : 0
                        pixelSize: 6
                        shade: Style.skin.skyShade
                        color: estampe.tone(estampe.lead, theme.sumi)
                        text: estampe.lead.headline.value
                    }
                    KitLabel {
                        x: estampe.eastward ? parent.width - width : 0
                        color: theme.sumi
                        style: Text.Outline
                        styleColor: Style.skin.skyShade
                        text: `${estampe.lead.headline.unit} ${estampe.lead.caption}`
                    }
                    Row {
                        x: estampe.eastward ? parent.width - width : 0
                        spacing: 9
                        layoutDirection: estampe.eastward ? Qt.RightToLeft : Qt.LeftToRight

                        Rectangle {
                            width: 27
                            height: 27
                            color: estampe.seal

                            KitLabel {
                                anchors.centerIn: parent
                                font.pixelSize: 17
                                color: "#fff8ea"
                                text: estampe.asleep ? "眠" : "機"
                            }
                        }
                        KitLabel {
                            anchors.verticalCenter: parent.verticalCenter
                            font.pixelSize: 24
                            color: theme.sumi
                            text: estampe.kanji[estampe.lead.metric]
                        }
                    }
                }
                Rectangle {
                    y: 228
                    width: parent.width
                    height: 3
                    color: theme.wood
                }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 228
                    spacing: 6
                    Repeater {
                        model: [...estampe.others, ...estampe.disks].slice(0, 6)
                        delegate: Item {
                            id: wish
                            required property var modelData
                            required property int index
                            readonly property var figures: modelData.figures
                            width: 51
                            height: 126
                            transformOrigin: Item.Top
                            rotation: 2.5 * Math.sin(estampe.beat * 0.07 + index * 1.3) * (0.4 + estampe.vitals.agitation)
                            Rectangle {
                                x: 24
                                width: 2
                                height: 12
                                color: theme.wood
                            }
                            Rectangle {
                                y: 12
                                width: parent.width
                                height: 114
                                color: "#fffaf0"
                                border.width: 1
                                border.color: "#cdb893"
                                Rectangle {
                                    anchors {
                                        left: parent.left
                                        right: parent.right
                                        bottom: parent.bottom
                                        margins: 1
                                    }
                                    height: Math.round((parent.height - 2) * wish.modelData.ratio)
                                    color: wish.modelData.warning ? "#ffb9b4" : ["#cfe0ef", "#f7d3dc", "#d9e8c8", "#f6e2b3", "#dcd3ee"][wish.index % 5]
                                }
                                Column {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    y: 6
                                    KitLabel {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        font.pixelSize: 18
                                        lineHeight: 0.95
                                        color: theme.sumi
                                        text: estampe.kanji[wish.modelData.metric].split("").join("\n")
                                    }
                                    KitLabel {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        width: Math.min(implicitWidth, 47)
                                        elide: Text.ElideLeft
                                        font.pixelSize: 9
                                        color: theme.sumi
                                        text: wish.modelData.label
                                    }
                                    KitLabel {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        font.pixelSize: 13
                                        font.weight: Font.Bold
                                        color: wish.modelData.warning ? "#c2182b" : theme.sumi
                                        text: wish.figures[0]
                                    }
                                    KitLabel {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        font.pixelSize: 9
                                        color: theme.sumi
                                        text: wish.figures[1] ? `/ ${wish.figures[1]}` : ""
                                    }
                                }
                            }
                        }
                    }
                }
                PixelText {
                    x: 15
                    y: 15
                    text: estampe.machine.name
                    color: theme.sumi
                }
                PixelText {
                    anchors.right: parent.right
                    anchors.rightMargin: 15
                    y: 15
                    color: theme.sumi
                    text: estampe.asleep ? Lang.tr("asleep") : estampe.machine.status
                }
            }
        }
    }

    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                const sway = lit ? Math.round(Math.sin(time * 0.14)) : 0;
                paintBlock(context, 11, 0, 1, 2, "#3a2a2a");
                paintBlock(context, 8 + sway, 2, 7, 1, "#2a1d1d");
                for (let line = 0; line < 12; line++) {
                    const half = [5, 6, 7, 7, 8, 8, 8, 8, 7, 7, 6, 5][line];
                    const glowing = lit ? 1 - Math.abs(line - 6) / 14 : 0.45;
                    for (let x = -half; x <= half; x++)
                        paintPixels(context, centre + x + sway, 3 + line, 1, line % 3 === 2 ? "#8e1626" : lit && Math.abs(x) < 4 * glowing ? "#ff7a4f" : lit ? "#d8323f" : "#a8545c");
                }
                stamp(context, ["..#..", "#####", "..#..", ".#.#.", "#...#"], centre - 2 + sway, 6, { "#": lit ? "#fff0c8" : "#f1d8d0" });
                paintBlock(context, 8 + sway, 15, 7, 1, "#2a1d1d");
                paintBlock(context, 11 + sway, 16, 1, 2, "#d8a02c");
            }
        }
    }

    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                disc(context, 9, (distance, angle) => {
                    const lobe = Math.abs(Math.cos(2.5 * (angle + Math.PI / 2 + Math.sin(time * 0.08) * 0.12)));
                    const reach = 5.6 + 3.6 * Math.pow(lobe, 0.7);
                    return distance > reach ? null : distance > reach - 1 ? "#f07ba0" : distance > 6 ? "#ffb3ca" : "#ffd9e4";
                });
                engrave(context, "#a01c3a");
            }
        }
    }

    Override {
        slot: "bar.world"

        BarWorld {
            onSettled: context => {
                const radius = Math.min(12, Math.floor(upper.height / 3));
                paintDisc(context, centre, upper.middle - 2, radius, vermilion);
                const foot = lower.bottom - 12;
                const peak = Math.max(lower.top + 6, foot - 34);
                for (let y = peak; y < foot + 14; y++) {
                    const half = Math.round(3 + Math.pow((y - peak) / (foot - peak), 1.3) * 15);
                    const snowline = peak + 10;
                    for (let x = centre - half; x < centre + half; x++) {
                        const snowy = y < snowline + 3 * Math.sin(x * 1.3);
                        paintPixels(context, x, y, 1, snowy ? "#ffffff" : blend("#4b5a8f", "#8d9dc6", dither(x, y) * (y - peak) / 40));
                    }
                }
            }
            onDrawn: context => {
                const visit = patrol(18, 0.34);
                const crane = craneFrames[Math.floor(time / 5) % craneFrames.length];
                paintSprite(context, visit.back ? mirrored(crane) : crane, visit.x, upper.middle - 8 + Math.round(5 * Math.sin(time * 0.05)), { "w": "#ffffff", "l": "#8d9dc6", "k": sumi, "r": vermilion, "b": "#c9973f" });
                for (let row = 0; row < 4; row++) {
                    const y = lower.bottom - 11 + row * 4;
                    const shift = Math.floor(time * (0.08 + row * 0.04) * (row % 2 ? 1 : -1));
                    for (let x = 0; x < columns; x++) {
                        const place = wrap(x + shift + row * 4, 8);
                        const crest = [2, 1, 0, 0, 0, 0, 1, 2][place];
                        paintBlock(context, x, y + crest, 1, 6, row % 2 ? "#3a5fa8" : "#2b4a8a");
                        paintPixels(context, x, y + crest, 1, "#f5f8ff");
                    }
                }
                for (let index = 0; index < 26; index++) {
                    const petal = drop(index, 0.55);
                    const x = Math.round(wrap(petal.x + 6 * Math.sin(time * 0.05 + index), columns));
                    const flat = Math.floor(time / 5 + index) % 2;
                    paintBlock(context, x, petal.y, flat ? 2 : 1, flat ? 1 : 2, index % 3 ? "#ff86a8" : "#e2557f");
                }
            }
        }
    }

    Override {
        slot: "overview.realm"

        Quest {
            seed: 3
            lakes: 0.95
            deep: "#2f6f86"
            water: "#4a93a5"
            foam: "#eafaf6"
            shore: "#ead9a8"
            land: "#8fb573"
            grove: "#7aa262"
            hill: "#a8c98a"
            trail: "#e8d3a2"
            plank: "#8a3f34"
            flora: [{ art: Flora.tree, inks: { "h": "#ffd3e2", "g": "#f79fc0", "G": "#d9709c", "t": "#5b3a3a" } }, { art: Flora.tree, inks: { "h": "#ffd3e2", "g": "#f79fc0", "G": "#d9709c", "t": "#5b3a3a" } }, { art: Flora.bush, inks: { "h": "#a9cf85", "g": "#6f9f5b", "G": "#4f7f47", "t": "#5a3a22" } }, { art: Flora.pine, inks: { "h": "#6fa56a", "g": "#4f8557", "G": "#35684a", "t": "#5a3a22" } }]
            landmarks: [{ art: theme.toriiFrames[0], inks: { "#": "#d42a40" }, many: 4 }, { art: Flora.lantern, inks: { "k": "#3b3b44", "h": "#c9c6bd", "g": "#a19d94", "G": "#76736d", "y": "#ffd98a" }, many: 5 }]
            hero: Flora.cat
            heroInks: ({ "#": "#ffffff", "e": "#ffffff", "k": "#17111a", "o": "#d42a40", "w": "#f79fc0" })
            heroColor: "#ffffff"
            heroFlipped: true
            flyer: theme.craneFrames
            flyerInks: ({ "w": "#ffffff", "l": "#8d9dc6", "k": "#17111a", "r": "#d42a40", "b": "#c9973f" })
        }
    }

    scene: PixelScene {
        property real fallen: 0
        readonly property int ground: rows - 3

        function paintFuji(context) {
            for (let y = 6; y < ground; y++) {
                const half = 4 + Math.pow((y - 6) / (ground - 6), 1.25) * 27;
                for (let x = -Math.round(half); x <= half; x++) {
                    const snow = y < 11 + Math.abs(Math.sin(x * 0.7)) * 3;
                    const shadow = x / half + dither(x + 64, y) * 0.5 > 0.35;
                    paintPixels(context, 40 + x, y, 1, faded(snow ? (shadow ? "#c9c3d9" : "#fbf5fa") : shadow ? "#3d3556" : "#544a75"));
                }
            }
        }

        function paintPetals(context) {
            const count = asleep ? 0 : 8 + Math.round(level * 40);
            for (let index = 0; index < count; index++) {
                const speed = 0.4 + scatter(index + 4) * 0.6;
                const x = wrap(scatter(index) * columns - fallen * speed * 1.3 + Math.sin(fallen * 0.2 + index) * 2, columns);
                const y = wrap(scatter(index + 50) * rows + fallen * speed * 0.6, rows);
                const turned = Math.floor(fallen * 0.3 + index) % 2;
                paintBlock(context, x, y, turned ? 2 : 1, 1, index % 3 ? tint : "#ffd9e5");
            }
        }

        onAdvanced: fallen += 0.25 + agitation * 1.8
        onDrawn: context => {
            paintDisc(context, 60, 8, 7, faded(stormy ? "#ff3b4a" : "#e8394f"));
            paintFuji(context);
            paintBlock(context, 0, ground, columns, 3, blend(Style.card, Style.track, 0.8));
            for (let x = 1; x < columns; x += 5)
                paintPixels(context, x + Math.floor(time / 8) % 5, ground + 1, 3, Style.muted);
            paintSprite(context, toriiFrames[0], 7, ground - 8, { "#": faded("#e04a3f") }, faded("#ff7a66"));
            paintPetals(context);
            if (asleep)
                paintSnore(context, 48, 3);
        }
    }
}
