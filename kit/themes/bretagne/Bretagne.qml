import QtQuick
import qs.modules.kit.core
import qs.modules.kit.machines
import qs.modules.kit.overview

Theme {
    id: theme
    card: "#0d1114"
    accent: "#8fc7c9"
    text: "#f2f4f4"
    focalHeight: 98

    skin: Skin {
        frame: ["#f1f1ec", "#101417", "#f1f1ec"]
        plate: Qt.alpha("#101417", 0.9)
        edge: "#f1f1ec"
        dim: "#a9b3b6"
        glow: "#a9e0e2"
        skyDim: "#c3cdd0"
        skyShade: Qt.alpha("#05080a", 0.8)
        padding: 14
        clearing: 222
        words: ({
            music: "Fest-noz",
            day: Lang.tr("The tide"),
            tasks: Lang.tr("At the quay"),
            promethee: "Kentoc'h mervel",
            level: Lang.tr("Wind force"),
            apps: Lang.tr("Today's crew"),
            crypto: Lang.tr("24 h tide"),
            coins: Lang.tr("Morning fish auction"),
            portfolio: Lang.tr("Treasure of Ys")
        })
    }

    readonly property var ermine: ["..#..", "#.#.#", "..#..", ".###.", "#.#.#"]

    component Ship: PixelSprite {
        required property World sea
        property real speed: 2.4
        property real start: 0
        property int keel: 27
        readonly property real distance: sea.travel * speed + start
        pixelSize: 3
        x: sea.snap(sea.crossing(distance, implicitWidth))
        y: sea.snap(sea.surfaceAt(x + implicitWidth / 2) + Math.sin(sea.beat * 0.12 + start) * 3 - keel)
        inks: ({ "m": "#7a5a3c", "h": "#d8404b", "k": "#a9b3b6", "r": "#c9553c", "n": "#23405c", "y": "#ffd98a" })
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: coast
            readonly property bool charted: module === "crypto"
            readonly property int lighthouse: snap(width * (module === "promethee" ? 0.82 : charted ? 0.64 : 0.5)) / 3
            readonly property int lantern: charted ? 25 : 18
            horizon: module === "machines" ? 141 : module === "promethee" ? 186 : 147
            swing: module === "machines" ? 60 : module === "promethee" ? 36 : 102

            PixelScene {
                anchors.fill: parent
                still: true
                vitals: coast.vitals
                cue: coast.outline
                onDrawn: context => {
                    const surfaceOf = x => Math.round(coast.surfaceAt(x * 3) / 3);
                    paintStars(context, Math.round(columns / 5), 8, 44);
                    for (let x = 0; x < columns; x++) {
                        const surface = surfaceOf(x);
                        const isle = Math.max(0, 4 - Math.abs(wrap(x + 26, 104) - 52) * 0.16 + scatter(x >> 2));
                        paintBlock(context, x, surface - 4 - isle, 1, isle + 6, "#1b2429");
                        for (let y = surface + 5; y < rows; y++)
                            paintPixels(context, x, y, 1, blend(Style.card, tint, 0.38 - Math.floor((y - surface) / 9 + dither(x, y)) * 0.045));
                        const sand = 5 + Math.round(2 * Math.sin(x * 0.06) + scatter(x >> 1));
                        paintBlock(context, x, rows - sand, 1, sand, blend(Style.card, faded("#d8c08c"), 0.5));
                        paintPixels(context, x, rows - 1 - Math.floor(scatter(x + 7) * 4), 1, blend(Style.card, faded("#d8c08c"), 0.38));
                        paintPixels(context, x, rows - sand, 1, blend(Style.card, "#ffffff", 0.55));
                    }
                    if (!coast.charted) {
                        const cliff = 24;
                        const summit = surfaceOf(6) - 8;
                        for (let x = 0; x < cliff; x++) {
                            const top = summit + Math.round(Math.pow(x / cliff, 3) * 16 + scatter(x) * 1.2);
                            paintBlock(context, x, top, 1, surfaceOf(x) + 6 - top, scatter(x >> 1) < 0.5 ? "#2c3438" : "#343e42");
                            if (top < surfaceOf(x))
                                paintBlock(context, x, top, 1, 2, faded("#6f8f56"));
                        }
                        [[2, 7], [8, 9], [14, 6]].forEach(([x, tall]) => {
                            paintBlock(context, x, summit - tall + 1, 3, tall, faded("#8b979b"));
                            paintBlock(context, x + 2, summit - tall + 2, 1, tall - 1, faded("#5a656b"));
                        });
                    }
                    const tower = coast.lighthouse;
                    const foot = surfaceOf(tower);
                    for (let x = -14; x <= 14; x++) {
                        const top = foot - Math.round(6 - Math.abs(x) * 0.42 + scatter(x + 40) * 2);
                        paintBlock(context, tower + x, top, 1, foot + 5 - top, scatter(x + 90) < 0.5 ? "#2c3438" : "#3a464b");
                    }
                    for (let y = coast.lantern + 3; y < foot - 4; y++) {
                        const half = 3 + Math.floor((y - coast.lantern) / 11);
                        const white = Math.floor((y - coast.lantern - 3) / 6) % 2 === 1;
                        paintBlock(context, tower - half, y, half * 2 + 1, 1, faded(white ? "#f4f4f0" : "#d8404b"));
                        paintBlock(context, tower + half - 1, y, 2, 1, faded(white ? "#c3c8cc" : "#a32c3a"));
                    }
                    paintBlock(context, tower - 5, coast.lantern + 2, 11, 1, faded("#8b979b"));
                    paintBlock(context, tower - 2, coast.lantern - 2, 5, 4, asleep ? Style.track : "#fff3c4");
                    paintBlock(context, tower - 3, coast.lantern - 3, 7, 1, faded("#d8404b"));
                    paintBlock(context, tower - 1, coast.lantern - 4, 3, 1, faded("#d8404b"));
                }
            }

            PixelScene {
                property real turned: 0
                visible: coast.awake
                width: parent.width
                height: (coast.lantern + 18) * 3
                interval: 120
                vitals: coast.vitals
                onAdvanced: turned += 0.05 + agitation * 0.2
                onDrawn: context => {
                    const sweep = Math.cos(turned);
                    const side = sweep < 0 ? -1 : 1;
                    const reach = Math.abs(sweep) * columns * 0.55;
                    for (let step = 4; step < reach; step++) {
                        const half = Math.min(16, Math.round(step * 0.1));
                        const strength = 0.55 * (1 - step / (columns * 0.56));
                        paintBlock(context, coast.lighthouse + side * step, coast.lantern - half, 1, half * 2 + 1, Qt.alpha("#ffe9a8", Math.ceil(strength * 6) / 14));
                    }
                }
            }

            Ship {
                sea: coast
                speed: -1.1
                start: coast.width * 0.72
                color: "#f1f1ec"
                keel: 30
                frames: [[".........m...........", "....rrrr.m.rrrrr.....", "...rrrrr.m.rrrrrr....", "..rrrrrr.m.rrrrrrr...", ".rrrrrrr.m.rrrrrrrr..", "rrrrrrrr.m.rrrrrrrrr.", ".........m...........", "nnnnnnnnnnnnnnnnnnnnn", ".nnynnynnynnynnynnnn.", "..kkkkkkkkkkkkkkkkk..", "...nnnnnnnnnnnnnnn..."]]
            }
            Ship {
                sea: coast
                start: coast.width * 0.3
                color: "#f4f4f0"
                frames: [["......m.......", ".....#m.......", "....##mk......", "...###mkk.....", "..####mkkk....", ".#####mkkkk...", "......m.......", "hhhhhhhhhhhhhh", ".hhhhhhhhhhhh.", "..hhhhhhhhhh.."]]
            }

            PixelScene {
                y: coast.snap(coast.horizon - coast.swing / 2) - 24
                width: parent.width
                height: coast.snap(coast.swing) + 48
                interval: 120
                vitals: coast.vitals
                onDrawn: context => {
                    const swing = asleep ? 0.4 : 0.7 + agitation * 2.5;
                    for (let x = 0; x < columns; x++) {
                        const calm = Math.round((coast.surfaceAt(x * 3) - y) / 3);
                        const crest = Math.round(calm + swing * (Math.sin(x * 0.16 + time * 0.16) + 0.5 * Math.sin(x * 0.37 - time * 0.23)));
                        paintBlock(context, x, crest, 1, 1, blend(Style.card, "#ffffff", 0.78));
                        paintBlock(context, x, crest + 1, 1, 3, blend(Style.card, tint, 0.62));
                        paintBlock(context, x, crest + 4, 1, Math.max(1, calm + 6 - crest - 4), blend(Style.card, tint, 0.42));
                    }
                }
            }

            Repeater {
                model: coast.asleep ? 0 : Math.round(coast.width / 105)
                delegate: PixelSprite {
                    required property int index
                    pixelSize: 3
                    interval: 260 + index * 70
                    color: "#e8edee"
                    x: coast.snap(coast.crossing(coast.travel * (1.6 + index * 0.3) + index * 173, 27))
                    y: coast.snap(coast.horizon - coast.swing / 2 - 27 - index % 3 * 12 + 6 * Math.sin(coast.beat * 0.06 + index))
                    frames: [["#.....#", ".#...#.", "..###.."], [".......", "###.###", "...#..."]]
                }
            }
        }
    }

    Override {
        slot: "kit.plate"

        Rectangle {
            id: pennant
            required property int place
            required property bool hot
            required property string title
            readonly property color bone: hot ? Style.alert : Style.skin.edge
            color: Style.skin.plate
            border.width: 2
            border.color: bone

            Repeater {
                model: 5
                delegate: Rectangle {
                    required property int index
                    readonly property real stripe: pennant.height / 9
                    y: Math.round((index * 2 + 1) * stripe) - (index === 4 ? stripe : 0)
                    visible: index < 4
                    width: 8
                    height: Math.round(stripe)
                    color: pennant.bone
                }
            }
        }
    }

    Override {
        slot: "kit.meter"

        Row {
            id: ermines
            required property real ratio
            required property color ink
            readonly property int count: Math.max(1, Math.floor((width + 4) / 14))
            readonly property int full: ratio > 0 ? Math.max(1, Math.round(ratio * count)) : 0
            spacing: 4

            Repeater {
                model: ermines.count
                delegate: PixelSprite {
                    required property int index
                    frames: [theme.ermine]
                    color: index < ermines.full ? ermines.ink : Qt.alpha(ermines.ink, 0.22)
                }
            }
        }
    }

    Override {
        slot: "machines.popup"

        MachineStage {
            radius: 6

            MachineWorld {
                id: mast
                implicitHeight: 432
                readonly property int stripe: 24
                readonly property color linen: asleep ? "#9aa1a5" : "#f1f1ec"
                readonly property color night: "#14181b"

                Rectangle {
                    x: 9
                    y: 171
                    width: 6
                    height: parent.height - y - 9
                    color: "#8b6a48"
                }
                Rectangle {
                    x: 6
                    y: 165
                    width: 12
                    height: 9
                    color: mast.asleep ? "#9aa1a5" : "#ffd98a"
                }

                Item {
                    id: flag
                    readonly property int canton: 122
                    x: 15
                    y: 186
                    width: parent.width - 21
                    height: mast.stripe * 9

                    Repeater {
                        model: 9
                        delegate: Rectangle {
                            required property int index
                            y: index * mast.stripe
                            width: flag.width - (index % 4 === 0 ? 0 : 3)
                            height: mast.stripe
                            color: index % 2 ? mast.linen : mast.night
                        }
                    }
                    Repeater {
                        model: [...mast.others, ...mast.disks].slice(0, 7)
                        delegate: Item {
                            id: band
                            required property var modelData
                            required property int index
                            readonly property bool gauge: index < mast.others.length
                            readonly property int row: gauge ? index + 1 : 4 + index - mast.others.length
                            readonly property bool pale: row % 2 === 1
                            readonly property color ink: modelData.warning ? (pale ? "#c2182b" : "#ff7480") : pale ? mast.night : "#f1f1ec"
                            x: row < 4 ? flag.canton : 0
                            y: row * mast.stripe
                            width: flag.width - x - 3
                            height: mast.stripe

                            KitLabel {
                                x: 10
                                y: 2
                                font.weight: Font.Bold
                                color: band.ink
                                text: band.modelData.label
                            }
                            KitLabel {
                                anchors.right: parent.right
                                anchors.rightMargin: 9
                                y: 2
                                color: band.ink
                                text: band.modelData.summary
                            }
                            Rectangle {
                                anchors.bottom: parent.bottom
                                width: Math.round(parent.width * band.modelData.ratio)
                                height: 4
                                color: band.modelData.warning ? "#e0293d" : "#4aa3a6"
                            }
                        }
                    }
                    Rectangle {
                        width: flag.canton
                        height: mast.stripe * 4
                        color: mast.linen

                        Repeater {
                            model: 9
                            delegate: PixelSprite {
                                required property int index
                                x: 8 + index % 5 * 24 + (index > 4 ? 12 : 0)
                                y: index > 4 ? 82 : 5
                                color: mast.night
                                frames: [theme.ermine]
                            }
                        }
                        PixelText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 22
                            pixelSize: 5
                            color: mast.stormy ? "#c2182b" : mast.night
                            text: mast.lead.headline.value
                        }
                        KitLabel {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 64
                            font.pixelSize: 10
                            color: mast.night
                            text: `${mast.lead.headline.unit} ${mast.lead.label} ${mast.lead.share}`.trim()
                        }
                    }
                }

                PixelText {
                    x: 15
                    y: 15
                    text: mast.machine.name
                    color: "#f2f4f4"
                    shade: Style.skin.skyShade
                }
                PixelText {
                    anchors.right: parent.right
                    anchors.rightMargin: 15
                    y: 15
                    color: "#f2f4f4"
                    shade: Style.skin.skyShade
                    text: mast.asleep ? Lang.tr("low tide") : mast.machine.status
                }
            }
        }
    }

    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                const turn = time * 0.28;
                if (lit) {
                    const reach = Math.round(Math.cos(turn) * 9);
                    for (let step = 1; step <= Math.abs(reach); step++)
                        paintBlock(context, centre + Math.sign(reach) * (step + 2), 6 - Math.floor(step / 4), 1, 2 + Math.floor(step / 4) * 2, over("#ffe9a0", 0.85 - step * 0.07));
                }
                paintBlock(context, 10, 0, 3, 1, "#d8343f");
                paintBlock(context, 9, 1, 5, 1, "#d8343f");
                paintBlock(context, 8, 2, 7, 2, "#d8343f");
                paintBlock(context, 8, 4, 7, 6, "#2b3a3f");
                paintBlock(context, 9, 4, 5, 6, lit ? "#ffd861" : "#56686d");
                paintBlock(context, 10, 5, 3, 4, lit ? "#fff7d6" : "#6d8085");
                paintBlock(context, 6, 10, 11, 1, "#e9efef");
                for (let line = 0; line < 7; line++)
                    paintBlock(context, 8 - (line > 3 ? 1 : 0), 11 + line, 7 + (line > 3 ? 2 : 0), 1, line % 4 < 2 ? "#f4f7f7" : "#d8343f");
            }
        }
    }

    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                const tilt = Math.sin(time * 0.12) * 0.3;
                disc(context, 8, (distance, angle) => distance > 5.6 ? (Math.floor((angle + tilt + Math.PI) / (Math.PI / 4)) % 2 ? "#e0424c" : distance > 7.6 ? "#c9d5d6" : "#ffffff") : "#12323a");
                engrave(context, "#ffffff");
            }
        }
    }

    Override {
        slot: "bar.world"

        BarWorld {
            readonly property int shore: lower.bottom - 9
            readonly property int lantern: shore - Math.min(46, lower.height - 16)

            onSettled: context => {
                sprinkle(context, 46, 3, over(Style.text, 0.35), Style.text);
                const tall = shore - lantern;
                for (let line = 5; line < tall; line++) {
                    const half = 3 + Math.round(line / tall * 3);
                    paintBlock(context, centre - half, lantern + line, half * 2, 1, Math.floor(line / 6) % 2 ? "#d8404b" : "#f2f4f4");
                    paintBlock(context, centre + half - 2, lantern + line, 2, 1, Math.floor(line / 6) % 2 ? "#a32c37" : "#b9c4c6");
                }
                paintBlock(context, centre - 5, lantern + 4, 10, 1, "#26333a");
                paintBlock(context, centre - 3, lantern, 6, 4, "#ffd98a");
                paintBlock(context, centre - 4, lantern - 1, 8, 1, "#d8404b");
                paintBlock(context, centre - 2, lantern - 3, 4, 2, "#d8404b");
                for (let x = 4; x < columns - 3; x++)
                    paintBlock(context, x, shore - 2 - Math.round(2 * Math.sin((x - 4) / 25 * Math.PI)), 1, 9, x % 5 ? "#39464b" : "#4b5a60");
            }
            onDrawn: context => {
                const turn = Math.cos(time * 0.07);
                const side = turn > 0 ? 1 : -1;
                const reach = Math.round(Math.abs(turn) * 13);
                for (let step = 0; step < reach; step++) {
                    const x = centre + (side > 0 ? 4 + step : -5 - step);
                    paintBlock(context, x, lantern + 1 - Math.floor(step / 3), 1, 2 + Math.floor(step / 3) * 2, Qt.alpha("#ffe9ae", 0.75 - step * 0.035));
                }
                for (let x = 0; x < columns; x++) {
                    const crest = shore + 1 + Math.round(1.6 * Math.sin(x * 0.3 + time * 0.14) + agitation * 2 * Math.sin(x * 0.7 - time * 0.3));
                    paintBlock(context, x, crest, 1, lower.bottom + 6 - crest, "#23555f");
                    paintBlock(context, x, crest, 1, 1, "#cfeeee");
                    if ((x + Math.floor(time / 5)) % 9 < 4)
                        paintPixels(context, x, crest + 4, 1, "#3f8791");
                }
                const mast = upper.top + 3;
                paintBlock(context, 3, mast, 1, Math.min(44, upper.height - 6), "#a9b3b6");
                for (let x = 0; x < 24; x++) {
                    const wave = Math.round((x / 24) * 2 * Math.sin(x * 0.35 - time * 0.3));
                    for (let line = 0; line < 9; line++) {
                        const canton = x < 10 && line < 5;
                        paintBlock(context, 4 + x, mast + 1 + line * 2 + wave, 1, 2, canton ? "#f2f4f4" : line % 2 ? "#f2f4f4" : "#14181a");
                    }
                    if (x < 10) {
                        for (const [column, line] of [[1, 1], [5, 1], [3, 4], [7, 4], [1, 7], [5, 7]]) {
                            if (x === column || x === column + 1)
                                paintBlock(context, 4 + x, mast + 1 + line + wave, 1, 2, "#14181a");
                        }
                    }
                }
                for (let gull = 0; gull < 2; gull++) {
                    const x = Math.floor(wrap(time * (0.25 + gull * 0.12) + gull * 19, columns + 12)) - 8;
                    const flapping = Math.floor(time / 4 + gull) % 2;
                    paintSprite(context, flapping ? ["##...##", "..###.."] : ["..###..", "##...##"], x, mast + 28 + gull * 9, { "#": "#f2f4f4" }, "#f2f4f4");
                }
            }
        }
    }

    Override {
        slot: "overview.realm"

        Quest {
            seed: 11
            lakes: 0.95
            deep: "#16414f"
            water: "#2f7383"
            foam: "#f1f8f6"
            shore: "#d9cba0"
            land: "#6f9465"
            grove: "#5a7f56"
            hill: "#8bab74"
            trail: "#cfc09a"
            plank: "#23405c"
            flora: [{ art: Flora.menhir, inks: { "h": "#dadfdd", "g": "#a3aba9", "G": "#737c7c" } }, { art: Flora.rock, inks: { "h": "#d0d5d2", "g": "#9aa3a2", "G": "#6f7879" } }, { art: Flora.bush, inks: { "h": "#ffe06a", "g": "#e8bf3a", "G": "#6f8f4a" } }, { art: Flora.bush, inks: { "h": "#c69ad6", "g": "#a072b5", "G": "#5f7f52" } }]
            landmarks: [{ art: Flora.beacon, inks: { "r": "#d8404b", "y": "#ffe9a0", "w": "#f4f4ee", "h": "#ffffff", "G": "#c0c6c4", "k": "#23303a" }, many: 5 }]
            hero: Flora.cat
            heroInks: ({ "#": "#ffffff", "e": "#ffffff", "k": "#101417", "o": "#101417", "w": "#101417" })
            heroColor: "#ffffff"
            heroFlipped: true
        }
    }

    scene: PixelScene {
        property real turned: 0
        readonly property int tower: 66
        readonly property int lantern: 5

        function seaAt(x) {
            const base = rows * (0.92 - level * 0.3);
            const swell = asleep ? 0.4 : 0.7 + agitation * 2.4;
            return Math.round(base + swell * (Math.sin(x * 0.16 + time * 0.16) + 0.5 * Math.sin(x * 0.37 - time * 0.23)));
        }

        function paintBeam(context) {
            const sweep = Math.cos(turned);
            const length = Math.abs(sweep) * 62;
            const side = sweep < 0 ? -1 : 1;
            for (let step = 2; step < length; step++) {
                const half = step * 0.12;
                for (let y = -Math.round(half); y <= Math.round(half); y++) {
                    const x = tower + 2 + side * step;
                    if (x >= 0 && x < columns && (1 - step / 66) * 0.75 > dither(x, y + 32))
                        paintPixels(context, x, lantern + y, 1, "#ffe9a8");
                }
            }
        }

        function paintLighthouse(context) {
            for (let y = lantern + 2; y < rows; y++) {
                const half = 2 + Math.floor((y - lantern) / 7);
                paintBlock(context, tower + 2 - half, y, half * 2 + 1, 1, faded(Math.floor((y - lantern - 2) / 4) % 2 ? "#f4f4f0" : "#d8404b"));
            }
            paintBlock(context, tower - 1, lantern + 1, 7, 1, faded("#5a656b"));
            paintBlock(context, tower + 1, lantern - 1, 3, 2, asleep ? Style.track : "#fff3c4");
            paintBlock(context, tower, lantern - 2, 5, 1, faded("#d8404b"));
            paintBlock(context, tower + 2, lantern - 3, 1, 1, faded("#d8404b"));
            for (let x = tower - 8; x < tower + 14; x++)
                paintBlock(context, x, rows - 5 - Math.round(scatter(x) * 2 - Math.abs(x - tower - 3) * 0.3), 1, 9, "#2c3438");
        }

        function paintFlag(context) {
            paintBlock(context, 8, 2, 1, rows - 2, Style.muted);
            for (let x = 0; x < 21; x++) {
                const wave = asleep ? Math.round(x * 0.2) : Math.round(Math.sin(x * 0.35 - time * (0.2 + agitation * 0.4)) * (x / 14));
                for (let y = 0; y < 9; y++) {
                    const canton = x < 9 && y < 4;
                    const ermine = canton && (x % 4 === 1 && y % 3 === 0 || x % 4 === 3 && y % 3 === 1);
                    const black = canton ? ermine : y % 2 === 0;
                    paintPixels(context, 9 + x, 3 + y + wave, 1, black ? "#23282b" : faded("#f4f4f0"));
                }
            }
        }

        function paintSea(context) {
            for (let x = 0; x < columns; x++) {
                const surface = seaAt(x);
                paintBlock(context, x, surface, 1, 1, blend(Style.card, tint, 0.95));
                for (let y = surface + 1; y < rows; y++)
                    paintPixels(context, x, y, 1, blend(Style.card, tint, (y - surface) * 0.12 < dither(x + time, y) ? 0.55 : 0.32));
            }
        }

        onAdvanced: turned += 0.05 + agitation * 0.3
        onDrawn: context => {
            paintStars(context, 14, 8, 14);
            if (!asleep)
                paintBeam(context);
            paintFlag(context);
            paintLighthouse(context);
            paintSea(context);
            if (asleep)
                paintSnore(context, tower + 8, 6);
        }
    }
}
