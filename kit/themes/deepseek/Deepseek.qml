import QtQuick
import qs.modules.kit.core
import qs.modules.kit.machines
import qs.modules.kit.overview

Theme {
    id: theme
    card: "#070d1f"
    accent: "#5b7cff"
    text: "#e2e8ff"

    readonly property var whaleFrames: [
        [
            "#.#..........########......",
            "###.......##############...",
            ".##.....##################.",
            ".###..#####################",
            "..##################e######",
            "...########################",
            "....######wwwwwwwwwwwwwwwww",
            "......####wwwwwwwwwwwwwww..",
            "........###.wwwwwwwwww.....",
            ".........###..............."
        ],
        [
            ".............########......",
            "#.#.......##############...",
            "###.....##################.",
            ".###..#####################",
            "..##################e######",
            "...########################",
            "....######wwwwwwwwwwwwwwwww",
            "......####wwwwwwwwwwwwwww..",
            "........###.wwwwwwwwww.....",
            ".........###..............."
        ]
    ]

    readonly property var submarine: [
        "...........###........",
        "...........#..........",
        ".........#####........",
        "#........##o##........",
        "##..################..",
        ".####################.",
        "####oo###oo###oo####ww",
        ".####################.",
        "##..################..",
        "#....................."
    ]

    skin: Skin {
        plate: Qt.alpha("#0a1536", 0.88)
        edge: "#7f97ff"
        ink: "#f0f3ff"
        dim: "#a3b2e6"
        glow: "#8ff3e8"
        sky: "#ffffff"
        skyDim: "#c3cffc"
        skyShade: Qt.alpha("#030716", 0.8)
        padding: 13
        clearing: 226
        words: ({
            music: Lang.tr("Whale song"),
            day: Lang.tr("The dive"),
            tasks: Lang.tr("Bottom of the bag"),
            promethee: "Deep focus",
            level: Lang.tr("Dive stop"),
            apps: Lang.tr("Today's shoal"),
            crypto: Lang.tr("24 h sonar"),
            coins: Lang.tr("Tracked species"),
            portfolio: Lang.tr("Sunken treasure")
        })
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: abyss
            readonly property bool measured: module === "machines"
            horizon: measured ? height - 33 : module === "promethee" ? 190 : 168
            swing: measured ? 18 : module === "promethee" ? 30 : 80

            PixelScene {
                anchors.fill: parent
                still: true
                vitals: abyss.vitals
                cue: abyss.outline
                onDrawn: context => {
                    const beds = Array.from({ length: columns }, (unused, x) => Math.round(abyss.surfaceAt(x * 3) / 3 + (abyss.measured ? 2.5 * Math.sin(x * 0.12) + 1.5 * Math.sin(x * 0.4) : 0)));
                    const deepest = Math.max(...beds);
                    const shades = [0.62, 0.46, 0.33, 0.22, 0.13, 0.06, 0].map(strength => blend("#050a1a", tint, strength));
                    const scale = abyss.measured ? 6.4 : 5;
                    for (let y = 0; y < deepest; y++) {
                        let start = 0;
                        let current = -1;
                        for (let x = 0; x <= columns; x++) {
                            const ray = 1.1 * Math.max(0, Math.sin((x + y * 0.6) * 0.13)) * (1 - y / deepest);
                            const shade = x < columns ? Math.min(6, Math.max(0, Math.floor(y / deepest * scale - ray + dither(x, y)))) : -1;
                            if (shade === current)
                                continue;
                            if (current >= 0)
                                paintPixels(context, start, y, x - start, shades[current]);
                            start = x;
                            current = shade;
                        }
                    }
                    if (!abyss.measured) {
                        for (let x = 0; x < columns; x++) {
                            const far = beds[x] - 7 - Math.round(4 * Math.sin(x * 0.09 + 2) + 2 * Math.sin(x * 0.27));
                            paintBlock(context, x, far, 1, beds[x] - far, blend("#050a1a", tint, 0.17));
                        }
                    }
                    for (let x = 0; x < columns; x++) {
                        for (let y = beds[x]; y < rows; y++) {
                            const stratum = Math.min(3, Math.floor((y - beds[x]) / 12 + dither(x, y)));
                            paintPixels(context, x, y, 1, ["#16224f", "#101a40", "#0b1330", "#070c22"][stratum]);
                        }
                        paintPixels(context, x, beds[x], 1, blend("#0b1330", tint, 0.75));
                        paintPixels(context, x, beds[x] + 1, 1, blend("#0b1330", tint, 0.4));
                    }
                    paintReef(context, beds);
                    paintCrystals(context, beds);
                }

                function paintReef(context, beds) {
                    const inks = ["#ff7fb0", "#ffb05e", "#5ee0c8", "#b79bff"];
                    for (let index = 0, x = 4; x < columns - 5; index++) {
                        const ink = faded(blend("#0b1330", inks[index % inks.length], 0.75));
                        const foot = beds[x] - 1;
                        const tall = abyss.measured ? 2 : 3 + Math.floor(scatter(index + 80) * 4);
                        if (index % 3 === 0) {
                            for (let step = 0; step < tall * 2; step++)
                                paintPixels(context, x + Math.round(Math.sin(step * 0.8 + index)), foot - step, 1, faded(blend("#0b1330", "#3fcf8f", 0.65)));
                        } else if (index % 3 === 1) {
                            paintBlock(context, x, foot - tall, 1, tall + 1, ink);
                            paintBlock(context, x - 2, foot - tall + 1, 1, 2, ink);
                            paintPixels(context, x - 1, foot - tall + 2, 1, ink);
                            paintBlock(context, x + 2, foot - tall, 1, 2, ink);
                            paintPixels(context, x + 1, foot - tall + 1, 1, ink);
                        } else {
                            paintPixels(context, x - 1, foot - 2, 3, ink);
                            paintPixels(context, x - 2, foot - 1, 5, ink);
                            paintPixels(context, x - 2, foot, 5, blend("#0b1330", ink, 0.6));
                        }
                        x += 6 + Math.floor(scatter(index + 31) * 12);
                    }
                }

                function paintCrystals(context, beds) {
                    for (let index = 0; index < columns * 0.4; index++) {
                        const x = Math.floor(scatter(index + 500) * columns);
                        const y = beds[x] + 6 + Math.floor(scatter(index + 900) * Math.max(1, rows - beds[x] - 6));
                        paintPixels(context, x, y, 1 + index % 2, blend("#0b1330", index % 5 ? tint : "#8ff3e8", 0.35));
                    }
                }
            }

            Repeater {
                model: abyss.asleep ? 0 : 7
                delegate: PixelSprite {
                    required property int index
                    readonly property real shoal: abyss.travel * -2.2 + abyss.width * 0.8
                    pixelSize: 3
                    mirrored: true
                    color: blendWater("#ffd75e")
                    inks: ({ "e": "#050a1c" })
                    x: abyss.snap(abyss.crossing(shoal + index % 4 * 24, 100))
                    y: abyss.snap((abyss.measured ? abyss.height * 0.8 : abyss.surfaceAt(x) - 36) + (index * 5 % 7) * 6 - 18 + 3 * Math.sin(abyss.beat * 0.2 + index))
                    frames: [["#.##.", "####e", "#.##."]]

                    function blendWater(ink) {
                        return Tones.blend("#101c4a", ink, abyss.measured ? 0.5 : 0.85);
                    }
                }
            }

            PixelSprite {
                id: whale
                pixelSize: 3
                interval: 540
                x: abyss.snap(abyss.asleep ? abyss.width * 0.4 : abyss.crossing(abyss.travel * 2.4 + abyss.width * 0.62, implicitWidth))
                y: abyss.snap((abyss.measured ? 81 + 36 * Math.sin(x * 0.012) : Math.max(90, abyss.surfaceAt(x + 39) - 60)) + 6 * Math.sin(abyss.beat * 0.07))
                color: abyss.asleep ? "#4a5678" : abyss.stormy ? "#d94a58" : "#4d6bfe"
                inks: ({ "w": abyss.asleep ? "#8f98b5" : "#dfe6ff", "e": "#050a1c" })
                opacity: abyss.measured ? 0.5 : 1
                frames: whaleFrames
            }

            Repeater {
                model: abyss.asleep ? 0 : Math.round(abyss.width / 30)
                delegate: Rectangle {
                    required property int index
                    readonly property real rise: abyss.wrap(abyss.beat * (1 + abyss.vitals.agitation * 4) + index * 73, Math.max(60, abyss.surfaceAt(x) - 12))
                    x: abyss.snap(12 + index * 30 + 4 * Math.sin(abyss.beat * 0.1 + index))
                    y: abyss.snap(abyss.surfaceAt(x) - 12 - rise)
                    width: index % 4 ? 3 : 6
                    height: width
                    color: index % 4 ? Qt.alpha("#ffffff", 0.35) : "transparent"
                    border.width: index % 4 ? 0 : 1
                    border.color: Qt.alpha("#ffffff", 0.6)
                }
            }
        }
    }

    Override {
        slot: "kit.plate"

        Rectangle {
            id: porthole
            required property int place
            required property bool hot
            required property string title
            readonly property color hull: hot ? Style.alert : Style.skin.edge
            radius: 14
            color: "#1b2858"
            border.width: 1
            border.color: Qt.alpha(hull, 0.8)

            Rectangle {
                anchors.fill: parent
                anchors.margins: 5
                radius: 9
                border.width: 1
                border.color: Qt.alpha(porthole.hull, 0.55)
                gradient: Gradient {
                    GradientStop { position: 0; color: "#16296a" }
                    GradientStop { position: 1; color: "#081029" }
                }
            }
            Repeater {
                model: 4
                delegate: Rectangle {
                    required property int index
                    x: index % 2 ? porthole.width - 8 : 5
                    y: index > 1 ? porthole.height - 8 : 5
                    width: 3
                    height: 3
                    color: Qt.lighter(porthole.hull, 1.2)
                }
            }
        }
    }

    Override {
        slot: "kit.meter"

        Row {
            id: bubbles
            required property real ratio
            required property color ink
            readonly property int count: Math.max(1, Math.floor((width + 3) / 12))
            readonly property int full: ratio > 0 ? Math.max(1, Math.round(ratio * count)) : 0
            spacing: 3

            Repeater {
                model: bubbles.count
                delegate: Rectangle {
                    required property int index
                    readonly property bool blown: index < bubbles.full
                    width: 9
                    height: 9
                    radius: 4.5
                    color: blown ? Qt.alpha(bubbles.ink, 0.85) : "transparent"
                    border.width: 1
                    border.color: Qt.alpha(bubbles.ink, blown ? 1 : 0.35)

                    Rectangle {
                        visible: parent.blown
                        x: 2
                        y: 2
                        width: 2
                        height: 2
                        color: "#ffffff"
                    }
                }
            }
        }
    }

    Override {
        slot: "machines.popup"

        MachineStage {
            radius: 14

            MachineWorld {
                id: dive
                implicitHeight: 432
                readonly property int shore: 42
                readonly property int bed: height - 33
                readonly property var fauna: [
                    ["...###...", ".#######.", "#########", "#e##e####", ".#.#.#.#.", ".#..#..#.", "#..#..#.."],
                    ["#...####..", "##.######.", "########e#", "##.######.", "#...####.."],
                    ["..o.......", ".o.####..#", "o.#e#####.", "..######..", ".w#w#####.", "...####..#"],
                    ["#..###..", "###oo#e#", "#..###.."],
                    ["....#....", "..#####..", "#########", "...###...", "..#...#.."],
                    ["..####..", ".#e##e#.", ".######.", "#.#..#.#", "#..##..#"]
                ]
                readonly property var berths: {
                    const order = readings.map((reading, index) => ({ index, y: shore + 18 + reading.ratio * (bed - shore - 66) })).sort((a, b) => a.y - b.y);
                    const tall = entry => entry.index === 0 ? 64 : 41;
                    order.forEach((entry, rank) => {
                        if (rank > 0)
                            entry.y = Math.max(entry.y, order[rank - 1].y + tall(order[rank - 1]));
                    });
                    let floor = bed - 6;
                    for (const entry of order.slice().reverse()) {
                        entry.y = Math.min(entry.y, floor - tall(entry));
                        floor = entry.y;
                    }
                    const places = [];
                    order.forEach(entry => places[entry.index] = entry.y);
                    return places;
                }

                Repeater {
                    model: 5
                    delegate: Item {
                        id: mark
                        required property int index
                        y: dive.shore + 18 + index * (dive.bed - dive.shore - 30) / 4
                        Rectangle {
                            width: 12
                            height: 3
                            color: Qt.alpha("#ffffff", 0.45)
                        }
                        KitLabel {
                            x: 16
                            y: -7
                            font.pixelSize: 10
                            color: Qt.alpha("#ffffff", 0.6)
                            text: `${mark.index * 25}%`
                        }
                    }
                }
                Rectangle {
                    y: dive.shore + 18
                    width: 3
                    height: dive.bed - dive.shore - 30
                    color: Qt.alpha("#ffffff", 0.45)
                }

                PixelText {
                    x: 15
                    y: 15
                    text: dive.machine.name
                    shade: "#66000000"
                }
                PixelText {
                    anchors.right: parent.right
                    anchors.rightMargin: 15
                    y: 15
                    shade: "#66000000"
                    text: dive.asleep ? "surface" : dive.machine.status
                }

                Repeater {
                    model: dive.readings
                    delegate: Item {
                        id: diver
                        required property var modelData
                        required property int index
                        readonly property bool leading: index === 0
                        readonly property color hue: dive.asleep ? "#7c88a8" : dive.tone(modelData, ["#ffc93c", "#6ff0e0", "#ffd75e", "#ff9ad5", "#ffa95e", "#b79bff"][index % 6])
                        x: 54
                        y: dive.berths[index] ?? 0
                        width: dive.width - 69

                        Behavior on y {
                            NumberAnimation { duration: 500; easing.type: Easing.OutCubic }
                        }

                        PixelSprite {
                            id: swimmer
                            pixelSize: 3
                            x: diver.leading ? Math.round(2 * Math.sin(dive.beat * 0.05)) * 3 : 15 + Math.round(4 * Math.sin(dive.beat * 0.04 + diver.index * 2)) * 3
                            y: Math.round(Math.sin(dive.beat * 0.08 + diver.index)) * 3
                            interval: 540
                            color: diver.hue
                            inks: ({ "w": "#dfe6ff", "e": "#050a1c", "o": "#fff3c4" })
                            frames: diver.leading ? [theme.submarine] : [dive.fauna[(diver.index - 1) % dive.fauna.length]]
                        }
                        Column {
                            anchors.right: parent.right
                            y: diver.leading ? 0 : -3
                            spacing: 1
                            PixelText {
                                anchors.right: parent.right
                                pixelSize: diver.leading ? 4 : 2
                                text: diver.leading ? diver.modelData.headline.value : diver.modelData.label
                                color: diver.leading ? dive.tone(diver.modelData, "#ffffff") : diver.hue
                                shade: "#99000000"
                            }
                            KitLabel {
                                anchors.right: parent.right
                                font.pixelSize: 11
                                color: "#e2e8ff"
                                text: diver.leading ? `${diver.modelData.headline.unit} ${diver.modelData.caption}` : diver.modelData.summary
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
                const glass = lit ? ["#8ff3e8", "#c9fff8"] : ["#33507a", "#486a96"];
                disc(context, 7, (distance, angle, x, y) => distance > 6.4 ? "#8a5a1e" : x + y < -6 ? "#ffe3a0" : "#d99a3c", centre, 8);
                disc(context, 4, (distance, angle, x, y) => distance > 3.5 ? "#8a5a1e" : x + y < -2 ? glass[1] : glass[0], centre, 8);
                if (lit) {
                    paintBlock(context, 9, 8, 1, 2, "#0a1536");
                    paintBlock(context, 13, 8, 1, 2, "#0a1536");
                }
                paintBlock(context, 6, 14, 11, 1, "#8a5a1e");
                paintBlock(context, 5, 15, 13, 3, "#d99a3c");
                for (const x of [6, 11, 16])
                    paintPixels(context, x, 16, 1, "#ffe3a0");
                paintBlock(context, 3, 6, 1, 5, "#b97d2b");
                paintBlock(context, 19, 6, 1, 5, "#b97d2b");
                if (lit) {
                    for (let index = 0; index < 3; index++) {
                        const rise = (time + index * 6) % 18;
                        paintBlock(context, 19 + Math.round(Math.sin(time * 0.4 + index)), 16 - rise, index === 1 ? 2 : 1, index === 1 ? 2 : 1, "#c9fff8");
                    }
                }
            }
        }
    }

    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                const bob = Math.round(Math.sin(time * 0.14));
                disc(context, 8, (distance, angle, x, y) => distance > 7.4 ? "#9fb4ff" : distance > 5.6 && angle > -2.7 && angle < -1.9 ? "#ffffff" : distance > 6 ? "#3f5bd8" : "#2c45b8", centre, middle + bob);
                engrave(context, "#ffffff", centre, middle + bob);
            }
        }
    }

    Override {
        slot: "bar.world"

        BarWorld {
            onSettled: context => {
                const shades = [0.5, 0.4, 0.3, 0.22, 0.14, 0.07].map(strength => over("#4d6bfe", strength));
                for (let y = 0; y < rows; y++) {
                    for (let x = 0; x < columns; x++)
                        paintPixels(context, x, y, 1, shades[Math.max(0, Math.min(5, Math.floor(y / rows * 6 - 0.5 + dither(x, y))))]);
                }
                for (let x = 0; x < columns; x++) {
                    const reef = 4 + Math.round(3 * Math.abs(Math.sin(x * 0.31)) + scatter(x) * 2);
                    paintBlock(context, x, lower.bottom - reef, 1, reef, x % 4 ? "#1a2a66" : "#263b8c");
                }
                for (const [x, ink] of [[4, "#ff7ad9"], [16, "#5ee7ff"], [25, "#ffb347"]]) {
                    for (let step = 0; step < 9; step++)
                        paintBlock(context, x + (step % 3) - 1, lower.bottom - 5 - step, step < 6 ? 3 : 1, 1, ink);
                }
            }
            onDrawn: context => {
                const visit = patrol(27, 0.32);
                const whale = whaleFrames[Math.floor(time / 5) % whaleFrames.length];
                paintSprite(context, visit.back ? mirrored(whale) : whale, visit.x, upper.middle - 5 + Math.round(4 * Math.sin(time * 0.06)), { "#": stormy ? "#d94a58" : "#6f88ff", "w": "#eef2ff", "e": "#050a1c" }, "#b4c3ff");
                const dive = patrol(22, 0.28, 40);
                paintSprite(context, dive.back ? mirrored(theme.submarine) : theme.submarine, dive.x, lower.top + 6 + Math.round(2 * Math.sin(time * 0.08)), { "#": "#ffc93c", "o": "#fff3c4", "w": "#a8ecff" }, "#ffe27a");
                for (let index = 0; index < 7; index++) {
                    const x = Math.floor(wrap(-time * (0.18 + index * 0.03) + index * 11, columns + 8)) - 6;
                    paintSprite(context, [".##..#", "######", ".##..#"], x, lower.top + 24 + index * 4, { "#": index % 2 ? "#ff7ad9" : "#5ee7ff" }, "#ffffff");
                }
                for (let index = 0; index < 18; index++) {
                    const bubble = drop(index, 0.8);
                    const size = bubble.grain > 0.7 ? 2 : 1;
                    paintBlock(context, bubble.x, rows - bubble.y, size, size, over("#dfe6ff", 0.75));
                }
            }
        }
    }

    Override {
        slot: "overview.realm"

        Circuit {
            board: "#0a1740"
            copper: "#3f63d8"
            resin: "#080d1d"
            pulses: ["#7ce0ff", "#5b7cff", "#ffffff"]
            mascot: theme.whaleFrames
            mascotColor: "#6f88ff"
            mascotInks: ({ "w": "#eef2ff", "e": "#050a1c" })
            silkscreen: "DEEPSEEK R1 671B"
        }
    }

    scene: PixelScene {
        property real swum: 34

        function paintDepths(context) {
            for (let y = 0; y < rows; y++) {
                for (let x = 0; x < columns; x++) {
                    const ray = 0.35 * Math.max(0, Math.sin((x + y * 0.8) * 0.16 + time * 0.02));
                    const light = (1 - y / rows) * 0.75 + ray * (1 - y / rows);
                    const shade = Math.floor(light * 3 + dither(x, y));
                    if (shade > 0)
                        paintPixels(context, x, y, 1, blend(Style.card, tint, shade * 0.13));
                }
            }
        }

        function paintBubbles(context) {
            const count = asleep ? 3 : 6 + Math.round(level * 26);
            for (let index = 0; index < count; index++) {
                const rise = wrap(scatter(index) * rows + time * (0.08 + scatter(index + 7) * 0.12 + agitation * 0.4), rows);
                const x = scatter(index + 30) * columns + Math.sin(time * 0.1 + index) * 1.5;
                const size = index % 5 === 0 ? 2 : 1;
                paintBlock(context, x, rows - rise, size, size, blend(Style.card, Style.text, 0.35 + scatter(index + 12) * 0.4));
            }
        }

        onAdvanced: swum += 0.3 + agitation * 1.8
        onDrawn: context => {
            paintDepths(context);
            paintBubbles(context);
            const whale = whaleFrames[asleep ? 0 : Math.floor(time / 6) % 2];
            const x = asleep ? 30 : Math.floor(swum % (columns + 30)) - 29;
            const y = Math.round(8 + Math.sin(time * 0.07) * (asleep ? 1 : 3));
            paintSprite(context, whale, x, y, { "#": faded(stormy ? "#d94a58" : "#4d6bfe"), "w": faded("#dfe6ff"), "e": "#050a1c" }, faded(stormy ? "#ff9aa3" : "#93a7ff"));
            if (asleep)
                paintSnore(context, x + 28, y);
        }
    }
}
