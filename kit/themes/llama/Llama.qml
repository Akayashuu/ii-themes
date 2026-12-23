import QtQuick
import qs.modules.kit.core
import qs.modules.kit.machines
import qs.modules.kit.overview

Theme {
    id: theme
    card: "#10141f"
    accent: "#6fa8ff"
    text: "#e8ecf5"
    focalHeight: 135
    skyline: 0.52

    readonly property var llamaFrames: [
        [
            ".........#.#.",
            ".........###.",
            ".........#e##",
            ".........####",
            ".........##..",
            "#........##..",
            "###bbbbb###..",
            ".##bobob###..",
            ".##bbbbb###..",
            ".##########..",
            ".#.#....#.#..",
            ".#.#....#.#.."
        ],
        [
            ".........#.#.",
            ".........###.",
            ".........#e##",
            ".........####",
            ".........##..",
            "#........##..",
            "###bbbbb###..",
            ".##bobob###..",
            ".##bbbbb###..",
            ".##########..",
            "..#.#..#.#...",
            "..#.#..#.#..."
        ]
    ]

    readonly property int soil: 126
    readonly property var condorFrames: [
        ["##.......##", ".###...###.", "...##w##...", ".....#....."],
        ["...........", "..##...##..", ".####w####.", "##...#...##"]
    ]

    function summitOf(level) {
        return Math.round((206 - level * 126) / 3) * 3;
    }

    skin: Skin {
        plate: "#4a2e20"
        edge: "#8a5a34"
        ink: "#fbeedd"
        dim: "#d9b896"
        glow: "#ffd75e"
        skyDim: "#c9d3ec"
        skyShade: Qt.alpha("#0a1020", 0.8)
        padding: 12
        clearing: 232
        words: ({
            music: Lang.tr("Pan flute"),
            day: Lang.tr("The ascent"),
            tasks: Lang.tr("In the saddlebag"),
            promethee: Lang.tr("Trek notebook"),
            level: Lang.tr("Altitude"),
            apps: Lang.tr("Climbing partners"),
            crypto: Lang.tr("24 h elevation"),
            coins: Lang.tr("Summits in sight"),
            portfolio: Lang.tr("Llama's saddlebag")
        })
    }

    Override {
        slot: "kit.plate"

        Rectangle {
            id: plank
            required property int place
            required property bool hot
            required property string title
            color: Style.skin.plate
            border.width: 3
            border.color: hot ? Style.alert : Style.skin.edge

            PixelScene {
                anchors.fill: parent
                anchors.margins: 3
                still: true
                vitals: ({ awake: true, asleep: false, stormy: false, level: 0, agitation: 0 })
                onDrawn: context => {
                    for (let y = 6; y < rows; y += 7) {
                        for (let x = 0; x < columns; x += 9)
                            paintPixels(context, x + Math.floor(scatter(x + y + plank.place) * 4), y, 7, "#3d2519");
                    }
                    [[1, 1], [columns - 2, 1], [1, rows - 2], [columns - 2, rows - 2]].forEach(([x, y]) => paintPixels(context, x, y, 1, "#d9a066"));
                }
            }
        }
    }

    Override {
        slot: "kit.meter"

        Canvas {
            id: weaving
            required property real ratio
            required property color ink
            readonly property var look: [ratio, ink, width]
            antialiasing: false
            onLookChanged: requestPaint()
            onPaint: {
                const context = getContext("2d");
                const knots = Math.floor(width / 3);
                const woven = Math.max(ratio > 0 ? 1 : 0, Math.round(ratio * knots));
                context.reset();
                for (let column = 0; column < knots; column++) {
                    const thread = [0, 1, 2, 1][column % 4];
                    for (let row = 0; row < 3; row++) {
                        const bright = thread === 1 ? row === 1 : thread === 2 ? row !== 1 : false;
                        context.fillStyle = column >= woven ? Qt.alpha(ink, bright ? 0.28 : 0.14) : bright ? Qt.lighter(ink, 1.5) : thread === 0 ? Qt.darker(ink, 1.35) : ink;
                        context.fillRect(column * 3, row * 3, 3, 3);
                    }
                }
            }
        }
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: andes
            readonly property bool charted: relief.length > stations
            readonly property int trail: snap(vista ? height - 54 : module === "machines" ? height - theme.soil : Style.skin.clearing + (module === "crypto" ? 14 : 0) - 6)
            readonly property var peaks: module === "promethee" ? [width * 0.76, width * 0.24] : Array.from({ length: stations }, (unused, index) => (index + 0.5) * width / stations)
            horizon: vista ? height * 0.52 : module === "machines" ? theme.summitOf(0.5) : module === "crypto" ? 150 : 158
            swing: vista ? 150 : module === "machines" ? theme.summitOf(0) - theme.summitOf(1) : module === "crypto" ? 96 : 30

            function crestAt(x) {
                if (charted)
                    return surfaceAt(x);
                return Math.min(...peaks.map((peak, index) => surfaceAt(peak) + (module === "promethee" ? index * 21 : 0) + Math.abs(x - peak) * 0.85));
            }

            PixelScene {
                anchors.fill: parent
                still: true
                vitals: andes.vitals
                cue: `${andes.outline}:${andes.trail}`
                onDrawn: context => {
                    const base = andes.trail / 3;
                    const dusk = [0.05, 0.14, 0.26].map(strength => blend(Style.card, tint, strength)).concat([blend(Style.card, faded("#ff9a8a"), 0.4), blend(Style.card, faded("#ffc48a"), 0.62)]);
                    for (let y = 0; y < base; y++) {
                        for (let x = 0; x < columns; x += 2)
                            paintPixels(context, x, y, 2, dusk[Math.min(4, Math.floor(y / base * 4.4 + dither(x >> 1, y)))]);
                    }
                    paintStars(context, Math.round(columns / 4), 21, base * 0.4);
                    const moon = andes.module === "machines" ? Qt.point(Math.round(columns * (andes.stations > 1 ? 1 / andes.stations : 0.2)), 24) : Qt.point(Math.round(columns * 0.56), 34);
                    paintDisc(context, moon.x, moon.y, 8, faded("#ffe9c4"));
                    paintDisc(context, moon.x - 3, moon.y - 2, 1, faded("#f0cfa0"));
                    paintDisc(context, moon.x + 3, moon.y + 3, 2, faded("#f0cfa0"));

                    const paintRange = (crestOf, rock, snow, thickness) => {
                        const crests = Array.from({ length: columns + 2 }, (unused, x) => Math.min(base - 3, Math.round(crestOf(x))));
                        for (let x = 0; x < columns; x++) {
                            const lit = crests[x + 2] <= crests[x];
                            const capped = Math.round(thickness + 2 * Math.sin(x * 0.9) + 2 * scatter(x));
                            for (let y = crests[x]; y < base; y++) {
                                const cap = y - crests[x] < capped;
                                const facet = Math.sin((y - crests[x]) * 0.35 + x * (lit ? 0.5 : -0.5)) > 0.55;
                                paintPixels(context, x, y, 1, cap ? (lit ? snow : blend(snow, "#6f86b8", 0.4)) : blend(rock, facet ? "#ffffff" : "#000000", facet ? 0.07 : lit ? 0 : 0.2));
                            }
                        }
                    };
                    const jagged = (x, period, seed) => Math.abs(wrap(x + seed, period) - period / 2) / (period / 2);
                    const distant = andes.vista ? base * 0.42 : andes.charted ? Math.min(base - 24, 30) : base - 38;
                    paintRange(x => distant + 14 - 9 * jagged(x, 46, 11) - 6 * jagged(x, 29, 4) + scatter(x >> 1), blend(Style.card, tint, 0.36), blend(Style.card, faded("#ffd9d0"), 0.6), 3);
                    paintRange(x => andes.crestAt(x * 3) / 3 + 1.6 * scatter(x >> 1), blend(Style.card, tint, 0.55), faded("#f4f7ff"), andes.charted ? 4 : 9);

                    const hill = x => base - 9 - Math.round(4 * Math.sin(x * 0.055 + 2) + 2 * Math.sin(x * 0.13));
                    for (let x = 0; x < columns; x++)
                        paintBlock(context, x, hill(x), 1, base - hill(x), faded(scatter(x) < 0.25 ? "#35714f" : "#2c6247"));
                    for (let x = 0; x < columns; x++) {
                        const turf = Math.round(base - 2 - Math.sin(x * 0.07));
                        paintBlock(context, x, turf, 1, base + 2 - turf, faded(scatter(x) < 0.3 ? "#63b05c" : "#4f8f4a"));
                        if (scatter(x + 3) < 0.12)
                            paintPixels(context, x, turf - 1, 1, faded(scatter(x + 5) < 0.5 ? "#ffd75e" : "#ff8fb0"));
                    }
                    const seam = Math.ceil(theme.soil / 9);
                    for (let y = base + 2; y < rows; y++) {
                        const dirt = faded(["#5c3f2e", "#4b3327", "#3b2822"][Math.min(2, Math.floor((y - base) / seam))]);
                        paintPixels(context, 0, y, columns, dirt);
                        for (let speck = 0; speck < columns / 18; speck++)
                            paintPixels(context, Math.floor(scatter(y * 7 + speck) * columns), y, 1 + speck % 2, blend(dirt, "#ffffff", 0.1));
                    }
                }
            }

            Repeater {
                model: Math.ceil(andes.width / 210)
                delegate: PixelSprite {
                    required property int index
                    pixelSize: 3
                    opacity: 0.32
                    color: "#ffffff"
                    frames: [index % 2 ? ["....#####......", "..#########....", "###############"] : ["......####.........", "..##########.......", "###################", "...###########....."]]
                    x: andes.snap(andes.crossing(andes.travel * (0.3 + index * 0.12) + index * 260, 60))
                    y: 57 + index * 27 % 54
                }
            }

            PixelSprite {
                readonly property real flight: andes.travel * 2.2
                visible: andes.awake
                pixelSize: 3
                interval: 420
                frames: theme.condorFrames
                color: "#141826"
                inks: ({ "w": "#f4f7ff" })
                x: andes.snap(andes.crossing(flight, 180))
                y: andes.snap(66 + 15 * Math.sin(flight * 0.02))
            }

            Repeater {
                model: 3
                delegate: PixelSprite {
                    required property int index
                    pixelSize: 3
                    x: andes.asleep ? andes.snap(andes.width / 2 - 66 + index * 48) : andes.snap(andes.crossing(andes.travel * 2.6 + (2 - index) * 57, 210))
                    y: andes.trail - 36
                    interval: 380 - 220 * andes.vitals.agitation
                    frames: andes.asleep ? theme.llamaFrames.slice(0, 1) : theme.llamaFrames
                    color: andes.asleep ? "#8c8f98" : ["#f1e4cf", "#c98f5e", "#fff8ec"][index]
                    inks: ({ "e": "#1b1410", "b": andes.asleep ? "#6d707a" : ["#e2476f", "#3fa9c9", "#8f5bd6"][index], "o": "#ffd75e" })
                }
            }
        }
    }

    Override {
        slot: "machines.popup"

        MachineStage {
            radius: 14

            MachineWorld {
                id: trek
                implicitHeight: 396
                readonly property int trail: height - theme.soil
                readonly property int summit: theme.summitOf(vitals.level)

                PixelText {
                    x: 15
                    y: 15
                    text: trek.machine.name
                }
                PixelText {
                    anchors.right: parent.right
                    anchors.rightMargin: 15
                    y: 15
                    color: Style.neutral
                    text: trek.asleep ? Lang.tr("camped") : trek.machine.status
                }

                Rectangle {
                    x: 156
                    y: trek.summit - 36
                    width: 3
                    height: 42
                    color: "#e8ecf5"
                    Rectangle {
                        x: 3
                        width: altitude.implicitWidth + 18
                        height: 27
                        color: trek.stormy ? Style.alert : trek.asleep ? Style.muted : "#e2476f"
                        PixelText {
                            id: altitude
                            x: 9
                            y: 7
                            color: "#ffffff"
                            text: trek.amount(trek.lead)
                        }
                    }
                }
                KitLabel {
                    x: 178
                    y: trek.summit - 6
                    font.pixelSize: 11
                    text: trek.asleep ? "" : trek.lead.share || trek.lead.subject
                }

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: trek.trail - 78
                    spacing: 96
                    Repeater {
                        model: trek.others.slice(0, 2)
                        delegate: Item {
                            id: post
                            required property var modelData
                            width: 96
                            height: 72
                            Rectangle {
                                x: 45
                                y: 30
                                width: 6
                                height: 42
                                color: "#5e3a20"
                            }
                            Rectangle {
                                width: parent.width
                                height: 36
                                color: "#8a5a34"
                                border.width: 3
                                border.color: "#5e3a20"
                                Column {
                                    anchors.centerIn: parent
                                    KitLabel {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        font.pixelSize: 10
                                        color: "#f3dcc0"
                                        text: post.modelData.label
                                    }
                                    KitLabel {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        font.pixelSize: 10
                                        font.weight: Font.Bold
                                        color: post.modelData.warning ? "#ffb3ba" : "#ffffff"
                                        text: post.modelData.figures.join(" / ")
                                    }
                                }
                            }
                        }
                    }
                }
                Repeater {
                    model: trek.disks.slice(0, 3)
                    delegate: Item {
                        id: stratum
                        required property var modelData
                        required property int index
                        readonly property real share: theme.soil / Math.max(1, Math.min(3, trek.disks.length))
                        y: trek.trail + index * share
                        width: trek.width
                        height: share
                        Meter {
                            x: 15
                            y: parent.height / 2 + 8
                            width: parent.width - 30
                            ratio: stratum.modelData.ratio
                            ink: trek.asleep ? Style.muted : trek.tone(stratum.modelData, ["#ffc93e", "#4fc4ac", "#a27cf5"][stratum.index % 3])
                        }
                        KitLabel {
                            x: 15
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.verticalCenterOffset: -4
                            font.weight: Font.Bold
                            text: stratum.modelData.label
                        }
                        KitLabel {
                            anchors.right: parent.right
                            anchors.rightMargin: 15
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.verticalCenterOffset: -4
                            color: trek.tone(stratum.modelData, "#f3dcc0")
                            text: stratum.modelData.summary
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
                disc(context, 9, (distance, angle) => {
                    const ray = Math.cos(angle * 8 + (lit ? time * 0.06 : 0));
                    return distance > 6.4 && ray > 0.2 && distance < 7.4 + ray * 1.8 ? (lit ? "#ff9a3c" : "#a07a55") : null;
                });
                disc(context, 6, distance => distance > 5.4 ? "#c98a1e" : lit ? "#ffd75e" : "#c9ae72");
                const wink = lit && time % 34 > 2;
                for (const x of [8, 13])
                    paintBlock(context, x, wink ? 7 : 8, 2, wink ? 2 : 1, "#5a3414");
                paintBlock(context, 11, 9, 1, 2, "#c98a1e");
                paintBlock(context, 9, 12, 5, 1, "#5a3414");
            }
        }
    }

    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                const steps = [4, 4, 4, 7, 7, 7, 9, 9, 9, 9, 9, 7, 7, 7, 4, 4, 4];
                steps.forEach((half, line) => {
                    for (let x = -half; x <= half; x++) {
                        const rim = Math.abs(x) === half || line === 0 || line === 16 || Math.abs(x) > (steps[line - 1] ?? 0) || Math.abs(x) > (steps[line + 1] ?? 0);
                        const gleam = wrap(x + line - time * 0.8, 60) < 3;
                        paintPixels(context, centre + x, 1 + line, 1, rim ? "#b9722a" : gleam ? "#fff3c0" : "#ffcf5a");
                    }
                });
                engrave(context, "#7a2f1a");
            }
        }
    }

    Override {
        slot: "bar.world"

        BarWorld {
            readonly property int meadow: lower.bottom - 6

            function ridgeAt(x, seed, peak) {
                const slope = Math.abs(x - seed);
                return peak + Math.round(slope * 1.9 + 2 * Math.sin(x * 0.9 + seed));
            }

            onSettled: context => {
                sprinkle(context, 50, 5, over(Style.text, 0.45), Style.text);
                paintDisc(context, 9, upper.top + 13, 6, "#fdeec2");
                const peaks = [[25, lower.top + 6, "#33415f", "#c8d5ee"], [10, lower.top + Math.round(lower.height * 0.3), "#46587f", "#ffffff"]];
                for (const [seed, peak, rock, snow] of peaks) {
                    for (let x = 0; x < columns; x++) {
                        const top = ridgeAt(x, seed, peak);
                        paintBlock(context, x, top, 1, Math.max(0, meadow + 8 - top), x > seed ? blend(rock, "#000000", 0.25) : rock);
                        const cap = Math.max(0, 14 - Math.abs(x - seed)) + (x % 3);
                        if (Math.abs(x - seed) < 9)
                            paintBlock(context, x, top, 1, cap, x > seed ? blend(snow, "#46587f", 0.35) : snow);
                    }
                }
                paintBlock(context, 0, meadow, columns, 10, "#3f7a4a");
                paintPixels(context, 0, meadow, columns, "#6fbf6a");
            }
            onDrawn: context => {
                const flight = patrol(11, 0.3);
                const condor = condorFrames[Math.floor(time / 6) % condorFrames.length];
                paintSprite(context, flight.back ? mirrored(condor) : condor, flight.x, upper.middle + Math.round(6 * Math.sin(time * 0.05)), { "#": "#d9deea", "w": "#ffffff" }, "#ffffff");
                for (const [index, blanket] of ["#e2476f", "#3fa9c9"].entries()) {
                    const stroll = patrol(13, 0.17 + index * 0.07, index * 60);
                    const llama = llamaFrames[Math.floor(time / 4 + index) % llamaFrames.length];
                    paintSprite(context, stroll.back ? mirrored(llama) : llama, stroll.x, meadow + 1 + index * 2 - llama.length, { "#": index ? "#c99a6b" : "#f1e4cf", "e": "#1b1410", "b": blanket, "o": "#ffd75e" }, index ? "#e0b688" : "#fff8ec");
                }
                for (let x = 1; x < columns; x += 4)
                    paintBlock(context, x + Math.round(0.6 * Math.sin(time * 0.1 + x)), meadow - 1, 1, 2, "#6fbf6a");
            }
        }
    }

    Override {
        slot: "overview.realm"

        Quest {
            seed: 23
            lakes: 0.95
            deep: "#28628a"
            water: "#4696b8"
            foam: "#e4f6f5"
            shore: "#dcb880"
            land: "#c79a5e"
            grove: "#b88a52"
            hill: "#dab377"
            trail: "#f0d9a8"
            plank: "#a8402f"
            flora: [{ art: Flora.cactus, inks: { "h": "#9fd08a", "g": "#5f9f5b", "G": "#3f7a47" } }, { art: Flora.rock, inks: { "h": "#f0c99a", "g": "#c08a5c", "G": "#8f5f42" } }, { art: Flora.bush, inks: { "h": "#cfcf7a", "g": "#a5a552", "G": "#7f7f3f", "t": "#5a3a22" } }]
            landmarks: [{ art: [".......ww.......", "......wwww......", ".....wwwggg.....", "....hwgwgGGG....", "...hhgghgGGGG...", "..hhgghggGGGGG..", ".hhgggghggGGGGG.", "hhgggghgggGGGGGG"], inks: { "w": "#ffffff", "h": "#b98f86", "g": "#94706f", "G": "#6f5259" }, many: 7 }]
            hero: theme.llamaFrames
            heroInks: ({ "e": "#1b1410", "b": "#e2476f", "o": "#ffd75e" })
            heroColor: "#fff3df"
            heroShine: "#ffffff"
            flyer: theme.condorFrames
            flyerInks: ({ "#": "#2a2430", "w": "#ffffff" })
        }
    }

    scene: PixelScene {
        property real walked: 0

        function paintRidge(context, seed, base, amplitude, speed, strength) {
            for (let x = 0; x < columns; x++) {
                const place = x + walked * speed;
                const peak = Math.abs(wrap(place + seed, 34) - 17) / 17;
                const minor = Math.abs(wrap(place * 1.7 + seed, 23) - 11.5) / 11.5;
                const top = Math.round(base - amplitude * (peak * 0.75 + minor * 0.25));
                paintBlock(context, x, top, 1, rows - top, blend(Style.card, tint, strength));
                if (peak > 0.72)
                    paintBlock(context, x, top, 1, 1 + Math.round((peak - 0.72) * 14), blend(Style.card, Style.text, strength + 0.3));
            }
        }

        function paintMeadow(context) {
            const grass = asleep ? "#4a4f57" : "#4f8f4a";
            paintBlock(context, 0, rows - 3, columns, 3, blend(Style.card, grass, 0.6));
            for (let x = 0; x < columns; x++) {
                const seed = Math.floor(x + walked);
                if (scatter(seed) < 0.4)
                    paintBlock(context, x, rows - 4, 1, 1, faded(scatter(seed + 0.5) < 0.12 ? "#ffd75e" : grass));
            }
        }

        onAdvanced: walked += asleep ? 0 : 0.35 + agitation * 2
        onDrawn: context => {
            paintStars(context, 14, 21, 10);
            paintRidge(context, 0, rows - 5, 6 + level * 13, 0.12, 0.24);
            paintRidge(context, 13, rows - 2, 4 + level * 6, 0.35, 0.4);
            paintMeadow(context);
            const llama = llamaFrames[asleep ? 0 : Math.floor(walked / 3) % 2];
            const y = rows - 2 - llama.length;
            paintSprite(context, llama, 34, y, { "#": faded("#f1e4cf"), "e": "#1b1410", "b": faded("#e2476f"), "o": faded("#ffd75e") }, faded("#fff8ec"));
            if (asleep)
                paintSnore(context, 48, y);
        }
    }
}
