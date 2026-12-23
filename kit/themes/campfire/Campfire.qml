import QtQuick
import qs.modules.kit.core
import qs.modules.kit.machines
import qs.modules.kit.overview

Theme {
    id: theme
    card: "#14100d"
    accent: "#ff9a3c"
    text: "#f3e6d8"
    skyline: 0.78

    skin: Skin {
        frame: ["#ffc861", "#ff7a2f", "#8a2f1a"]
        plate: "#3b2618"
        edge: "#7a5233"
        ink: "#fff3e2"
        dim: "#d3b899"
        glow: "#ffc861"
        sky: "#ffeeda"
        skyDim: "#d8c3b2"
        skyShade: Qt.alpha("#080a14", 0.8)
        padding: 12
        clearing: 226
        words: ({
            music: Lang.tr("Fireside evening"),
            day: Lang.tr("The day"),
            tasks: Lang.tr("Before bed"),
            promethee: Lang.tr("Fireside evening"),
            level: Lang.tr("Log"),
            apps: Lang.tr("Around the fire"),
            crypto: Lang.tr("24 h ridges"),
            coins: Lang.tr("Today's tracks"),
            portfolio: Lang.tr("Backpack")
        })
    }

    readonly property var wood: ["#4a2f1e", "#553722", "#41291a", "#503420"]

    readonly property var foxFrames: [
        [
            "..............o..o",
            "oo............oooo",
            "wooo..........oeoe",
            ".wooo.ooooooooooow",
            "..ooooooooooooooww",
            "....ooooooooooo...",
            "....oooooowwoo....",
            "....k.k....k.k....",
            "...k...k..k...k..."
        ],
        [
            "..............o..o",
            "..............oooo",
            "ooo...........oeoe",
            "woooo.ooooooooooow",
            ".wooooooooooooooww",
            "....ooooooooooo...",
            "....oooooowwoo....",
            ".....kk.....kk....",
            ".....kk.....kk...."
        ]
    ]

    component Blaze: PixelScene {
        property var heat: []
        property int hearth: 56
        readonly property real reach: 5 + level * 9
        readonly property var embers: [
            blend(Style.card, tint, 0.3),
            blend(Style.card, tint, 0.62),
            tint,
            blend(tint, Qt.color("#ffe27a"), 0.6),
            Qt.color("#fff3c4")
        ]

        function fuelAt(x) {
            const distance = Math.abs(x - hearth) / reach;
            if (asleep || distance >= 1)
                return 0;
            return (1 - distance * distance * 0.75) * (0.75 + Math.random() * 0.25);
        }

        function burn() {
            const next = heat.length === columns * rows ? heat : new Array(columns * rows).fill(0);
            const cooling = 1.8 / (rows * (0.6 + agitation * 0.8));
            for (let x = 0; x < columns; x++)
                next[(rows - 1) * columns + x] = fuelAt(x);
            for (let y = 0; y < rows - 1; y++) {
                for (let x = 0; x < columns; x++) {
                    const inward = Math.sign(hearth - x) * (Math.random() < 0.3 ? 1 : 0);
                    const wind = Math.random() < 0.35 ? Math.floor(Math.random() * 3) - 1 : inward;
                    const source = Math.max(0, Math.min(columns - 1, x + wind));
                    next[y * columns + x] = Math.max(0, next[(y + 1) * columns + source] - Math.random() * cooling);
                }
            }
            heat = next;
        }

        function paintFire(context) {
            for (let y = 0; y < rows - 1; y++) {
                for (let x = 0; x < columns; x++) {
                    const warmth = heat[y * columns + x] ?? 0;
                    if (warmth < 0.12)
                        continue;
                    const shade = Math.floor(warmth * embers.length + (dither(x, y) - 0.5) * 0.7);
                    paintPixels(context, x, y, 1, embers[Math.max(0, Math.min(embers.length - 1, shade))]);
                }
            }
            const half = Math.round(reach * 0.9);
            paintPixels(context, hearth - half, rows - 3, half * 2, "#6b4630");
            paintPixels(context, hearth - half - 2, rows - 2, half * 2 + 4, "#4a2f20");
            for (let x = hearth - half; x < hearth + half; x += 5)
                paintPixels(context, x, rows - 2, 1, asleep ? "#6b4630" : embers[2]);
            if (asleep)
                paintSmoke(context);
        }

        function paintSmoke(context) {
            for (let puff = 0; puff < 5; puff++) {
                const rise = (time * 0.25 + puff * 4) % 20;
                const x = Math.round(hearth + Math.sin(rise * 0.4 + puff) * 2);
                paintPixels(context, x, Math.round(rows - 4 - rise), 2, blend(Style.card, Style.muted, 0.7 - rise * 0.03));
            }
        }

        function kindle() {
            if (columns < 1 || rows < 1)
                return;
            for (let round = 0; round < rows; round++)
                burn();
        }

        onColumnsChanged: kindle()
        onRowsChanged: kindle()
        onAdvanced: burn()
    }

    component Bonfire: Blaze {
        hearth: Math.floor(columns / 2)
        onDrawn: context => paintFire(context)
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: forest
            readonly property bool camping: module === "machines"
            readonly property real hearth: snap(width * (vista ? 0.5 : module === "promethee" ? 0.74 : 0.62))
            readonly property real tent: snap(vista ? width * 0.61 : camping ? width / stations - (stations > 1 ? 6 : 42) : module === "promethee" ? width * 0.14 : width * 0.9)
            readonly property color glow: asleep ? "#5a5048" : tint
            horizon: camping ? 273 : module === "promethee" ? 192 : 147
            swing: camping ? 24 : module === "promethee" ? 30 : 102

            PixelScene {
                anchors.fill: parent
                still: true
                vitals: forest.vitals
                cue: forest.outline
                onDrawn: context => {
                    const grounds = Array.from({ length: columns }, (unused, x) => Math.round(forest.surfaceAt(x * 3) / 3));
                    const groundAt = x => grounds[Math.max(0, Math.min(columns - 1, Math.round(x)))];
                    const deepest = Math.max(...grounds);
                    for (let y = 0; y < deepest; y++)
                        paintPixels(context, 0, y, columns, blend("#0c1020", stormy ? "#5a2030" : "#34264a", Math.floor(y / deepest * 8) / 8));
                    paintStars(context, Math.round(columns / 3.5), 7, deepest * 0.6);
                    const moon = Math.round(columns * (forest.camping ? 0.61 / forest.stations : forest.module === "promethee" ? 0.86 : 0.59));
                    const moonrise = forest.camping ? 11 : forest.module === "promethee" ? 22 : 11;
                    paintDisc(context, moon, moonrise, 6, faded("#f6e8c0"));
                    paintDisc(context, moon + 3, moonrise - 2, 5, "#141428");
                    const ridge = Math.min(...grounds) - (forest.camping ? 26 : 5);
                    for (let x = 0; x < columns; x++) {
                        const peak = Math.round(ridge + 7 * Math.sin(x * 0.045 + 1) + 4 * Math.sin(x * 0.11) + scatter(x >> 2) * 2);
                        paintBlock(context, x, peak, 1, deepest - peak, "#1a1a2e");
                    }
                    const spruce = (centre, foot, tall, ink) => {
                        for (let step = 0; step < tall; step++) {
                            const half = Math.round((step % 7) * 0.5 + step * 0.17);
                            paintBlock(context, centre - half, foot - tall + step, half * 2 + 1, 1, ink);
                        }
                        paintBlock(context, centre - 1, foot, 3, 4, "#1c130e");
                    };
                    const stature = forest.camping ? 1 : forest.module === "promethee" ? 0.55 : 0.42;
                    for (let index = 0; index * 8 < columns + 8; index++)
                        spruce(index * 8 - 1, groundAt(index * 8) - 2, Math.round((26 + scatter(index + 2) * 17) * stature), "#152029");
                    for (let index = 0; index * 13 < columns; index++) {
                        const x = Math.round(index * 13 + scatter(index + 60) * 6);
                        if (scatter(index + 11) < 0.5)
                            spruce(x, groundAt(x) + 1, Math.round((36 + scatter(index + 23) * 14) * stature), "#0e1a13");
                    }
                    const pitch = Math.round(forest.tent / 3);
                    const canvas = forest.camping ? 21 : 13;
                    for (let step = 0; step < canvas; step++) {
                        const y = groundAt(pitch) - canvas + step + 1;
                        paintBlock(context, pitch - step * 0.8, y, step * 0.8, 1, blend("#3a2a4a", forest.glow, asleep ? 0.1 : 0.55));
                        paintBlock(context, pitch, y, step * 0.8 + 1, 1, "#4a365e");
                        if (step > canvas * 0.4)
                            paintBlock(context, pitch - 3 - (step - canvas * 0.4) * 0.45, y, (step - canvas * 0.4) * 0.45, 1, "#1b1220");
                    }
                    for (let x = 0; x < columns; x++) {
                        const ground = groundAt(x);
                        for (let y = ground; y < rows; y++) {
                            const stratum = Math.min(3, Math.floor((y - ground) / 14 + dither(x, y) * 0.8));
                            paintPixels(context, x, y, 1, ["#2a1d15", "#231812", "#1c130f", "#160f0c"][stratum]);
                        }
                        const warmth = asleep ? 0 : forest.camping ? 0.8 - Math.abs(wrap(x, columns / forest.stations) - columns / forest.stations / 2) / 34 : 0.8 - Math.abs(x - forest.hearth / 3) / 24;
                        paintBlock(context, x, ground, 1, 2, warmth > dither(x, 1) ? blend("#2c3a22", forest.glow, 0.5) : "#2f4527");
                        if (scatter(x) < 0.35)
                            paintPixels(context, x, ground - 1, 1, "#3d5930");
                    }
                    for (let pebble = 0; pebble < columns * 0.7; pebble++) {
                        const x = Math.floor(scatter(pebble + 400) * columns);
                        const y = groundAt(x) + 5 + Math.floor(scatter(pebble + 700) * (rows - groundAt(x) - 5));
                        paintPixels(context, x, y, 1 + pebble % 3, pebble % 4 ? "#33241a" : "#4a3a2c");
                    }
                }
            }

            Loader {
                active: forest.vista || !forest.camping
                x: forest.hearth - width / 2
                y: forest.snap(forest.surfaceAt(forest.hearth)) - height + 6
                width: 93
                height: 78
                sourceComponent: Bonfire {
                    vitals: forest.vitals
                }
            }

            PixelSprite {
                id: fox
                pixelSize: 3
                interval: 220
                x: forest.snap(forest.asleep ? forest.width * 0.3 : forest.crossing(forest.travel * 3 + forest.width * 0.3, implicitWidth))
                y: forest.snap(forest.surfaceAt(x + implicitWidth / 2)) - implicitHeight + 3
                color: "#d9662c"
                highlight: "#d9662c"
                inks: ({ "w": "#ffe8d0", "k": "#2b1a16", "e": "#1a1014" })
                frames: forest.asleep ? [[
                    "...........o..o.",
                    "....ooooo..oooo.",
                    "..ooooooooooooo.",
                    ".ooooooooooookok",
                    "wwooooooooooooow",
                    ".wwwoooooooowww."
                ]] : foxFrames
            }

            Repeater {
                model: forest.asleep ? 0 : Math.round(forest.width / 34)
                delegate: Rectangle {
                    required property int index
                    readonly property real distance: forest.travel * (0.7 + index % 3 * 0.3) + index * 67
                    width: 3
                    height: 3
                    x: forest.snap(forest.crossing(distance, 6))
                    y: forest.snap(forest.surfaceAt(x) - 21 - index % 4 * 15 + 12 * Math.sin(forest.beat * 0.07 + index * 1.7))
                    color: "#e8ff8a"
                    opacity: 0.5 + 0.5 * Math.sin(forest.beat * 0.16 + index * 2.3)
                }
            }
        }
    }

    component Grain: Item {
        id: grain
        required property int place
        property color shade: "#2b1a10"
        clip: true

        Repeater {
            model: Math.max(0, Math.floor(grain.height / 9))
            delegate: Rectangle {
                required property int index
                readonly property int knot: (index * 53 + grain.place * 37) % 90
                x: 6 + knot
                y: 6 + index * 9
                width: Math.max(12, grain.width * 0.9 - knot - (index * 41 + grain.place * 23) % 110)
                height: 2
                color: Qt.alpha(grain.shade, 0.32)
            }
        }
    }

    Override {
        slot: "kit.plate"

        Item {
            id: board
            required property int place
            required property bool hot
            required property string title

            Repeater {
                model: 2
                delegate: Rectangle {
                    required property int index
                    x: index ? board.width - 21 : 18
                    y: -9
                    width: 3
                    height: 12
                    color: "#b08a5c"
                }
            }
            Rectangle {
                anchors.fill: parent
                radius: 5
                color: theme.wood[board.place % theme.wood.length]
                border.width: 3
                border.color: board.hot ? Style.alert : "#7a5233"

                Grain {
                    anchors.fill: parent
                    anchors.margins: 4
                    place: board.place
                }
                Repeater {
                    model: 2
                    delegate: Rectangle {
                        required property int index
                        x: index ? board.width - 21 : 18
                        y: 5
                        width: 3
                        height: 3
                        color: "#c9b8a4"
                    }
                }
            }
        }
    }

    Override {
        slot: "kit.meter"

        Item {
            id: brand
            required property real ratio
            required property color ink
            readonly property real burnt: Math.round(width * ratio)

            Rectangle {
                width: parent.width
                height: 8
                radius: 4
                color: "#24150c"
            }
            Rectangle {
                visible: brand.ratio > 0
                width: Math.max(8, brand.burnt)
                height: 8
                radius: 4
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "#8f3a1a" }
                    GradientStop { position: 1; color: "#ff9a3c" }
                }
            }
            PixelSprite {
                visible: brand.ratio > 0
                x: Math.min(brand.width - width, Math.max(0, brand.burnt - 8))
                y: -5
                interval: 260
                color: "#ff7a2c"
                highlight: "#ffe27a"
                frames: [["..#..", ".##..", ".###.", "##o##", "#ooo#", "#ooo#", ".###."], ["...#.", "..##.", ".###.", "##o#.", "#oo##", "#ooo#", ".###."]]
            }
        }
    }

    Override {
        slot: "machines.popup"

        MachineStage {
            radius: 14

            MachineWorld {
                id: camp
                implicitHeight: 420
                readonly property int clearing: 279

                Bonfire {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: camp.clearing - height + 6
                    width: 135
                    height: 108
                    vitals: camp.vitals
                }

                Row {
                    x: 15
                    y: 42
                    spacing: 8
                    PixelText {
                        pixelSize: 5
                        shade: Style.skin.skyShade
                        color: camp.tone(camp.lead, "#ffd9a0")
                        text: camp.lead.headline.value
                    }
                    KitLabel {
                        y: 22
                        text: `${camp.lead.headline.unit} ${camp.lead.caption}`
                    }
                }
                Repeater {
                    model: 35
                    delegate: Rectangle {
                        required property int index
                        x: index * 9
                        y: Math.round((93 + 15 * Math.sin(index / 34 * Math.PI)) / 3) * 3
                        width: 9
                        height: 3
                        color: "#6b5540"
                    }
                }
                Repeater {
                    model: camp.others
                    delegate: Item {
                        id: lantern
                        required property var modelData
                        required property int index
                        readonly property color light: camp.asleep ? "#5a5048" : camp.tone(modelData, "#ffc861")
                        x: camp.width * (index + 1) / (camp.others.length + 1) - 36
                        y: 108
                        width: 72
                        transformOrigin: Item.Top
                        rotation: 3 * Math.sin(camp.beat * 0.08 + index * 2)
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 6
                            width: 72
                            height: 48
                            radius: 24
                            color: Qt.alpha(lantern.light, 0.12 + 0.22 * lantern.modelData.ratio)
                        }
                        Rectangle {
                            x: 27
                            width: 18
                            height: 6
                            color: "#6b4a30"
                        }
                        Rectangle {
                            x: 12
                            y: 6
                            width: 48
                            height: 39
                            radius: 12
                            color: Tones.blend("#4a2f1c", lantern.light, 0.35 + 0.65 * lantern.modelData.ratio)
                            PixelText {
                                anchors.centerIn: parent
                                color: "#2a180c"
                                text: camp.share(lantern.modelData).replace(/\s/g, "")
                            }
                        }
                        KitLabel {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 48
                            font.pixelSize: 11
                            style: Text.Raised
                            styleColor: Style.skin.skyShade
                            text: lantern.modelData.metric === "cpu" ? lantern.modelData.label : `${lantern.modelData.label} ${lantern.modelData.figures.join("/")}`
                        }
                    }
                }
                Column {
                    x: 15
                    y: camp.clearing + 21
                    width: parent.width - 30
                    spacing: 8
                    Repeater {
                        model: camp.disks
                        delegate: Rectangle {
                            id: log
                            required property var modelData
                            width: parent.width
                            height: 30
                            radius: 15
                            color: "#5c3c26"
                            Rectangle {
                                width: Math.max(30, parent.width * log.modelData.ratio)
                                height: parent.height
                                radius: 15
                                color: camp.asleep ? "#6d5a4a" : log.modelData.warning ? "#d8404b" : "#b5622a"
                            }
                            Rectangle {
                                x: 3
                                y: 3
                                width: 24
                                height: 24
                                radius: 12
                                color: "#d9a870"
                                border.width: 3
                                border.color: "#a87445"
                                Rectangle {
                                    anchors.centerIn: parent
                                    width: 8
                                    height: 8
                                    radius: 4
                                    color: "transparent"
                                    border.width: 2
                                    border.color: "#a87445"
                                }
                            }
                            KitLabel {
                                x: 36
                                anchors.verticalCenter: parent.verticalCenter
                                font.weight: Font.Bold
                                color: "#fff3e2"
                                text: log.modelData.label
                            }
                            KitLabel {
                                anchors.right: parent.right
                                anchors.rightMargin: 14
                                anchors.verticalCenter: parent.verticalCenter
                                color: "#fff3e2"
                                text: log.modelData.summary
                            }
                        }
                    }
                }
                PixelText {
                    x: 15
                    y: 15
                    text: camp.machine.name
                    color: "#f3e6d8"
                    shade: Style.skin.skyShade
                }
                PixelText {
                    anchors.right: parent.right
                    anchors.rightMargin: 15
                    y: 15
                    color: "#f3e6d8"
                    shade: Style.skin.skyShade
                    text: camp.asleep ? Lang.tr("embers") : camp.machine.status
                }
            }
        }
    }

    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                if (lit) {
                    flame(context, centre, 11, 11, 13, ["#ff5a1f", "#ff9a3c", "#ffe08a"]);
                    for (let index = 0; index < 4; index++) {
                        const rise = (time + index * 5) % 18;
                        paintPixels(context, centre - 5 + index * 3 + Math.round(Math.sin(time * 0.3 + index)), 11 - rise, 1, "#ffc861");
                    }
                } else {
                    for (let line = 0; line < 8; line++)
                        paintPixels(context, centre + Math.round(Math.sin(line * 0.9) * 1.4), 9 - line, 1, over(Style.text, 0.75 - line * 0.08));
                }
                if (!lit)
                    paintBlock(context, 9, 10, 5, 1, "#ff7a2f");
                paintBlock(context, 7, 11, 9, 2, "#c98a4b");
                paintBlock(context, 8, 13, 7, 1, "#8f5a2d");
                paintBlock(context, 9, 14, 5, 4, "#6e4322");
                paintBlock(context, 10, 14, 1, 4, "#94602f");
            }
        }
    }

    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                disc(context, 8, (distance, angle) => distance > 7 ? "#5a3720" : distance > 6 ? "#7b4d2b" : Math.round(distance + Math.sin(angle * 3) * 0.4) % 2 ? "#e8b67a" : "#f3cb93");
                engrave(context, "#4a2a14");
            }
        }
    }

    Override {
        slot: "bar.world"

        BarWorld {
            readonly property int hearth: lower.bottom - 5
            readonly property int blaze: Math.min(38, lower.height - 14)

            onSettled: context => {
                sprinkle(context, 60, 7, over(Style.text, 0.4), Style.text);
                paintDisc(context, 22, upper.top + 12, 6, "#f7e3b4");
                paintDisc(context, 25, upper.top + 10, 5, ground);
                paintBlock(context, 0, hearth, columns, 8, "#2c2118");
                for (let x = 0; x < columns; x += 3)
                    paintBlock(context, x, hearth - 1 - (x % 2), 1, 2, "#3f4a28");
                paintBlock(context, 5, hearth - 3, 22, 3, "#553722");
                paintBlock(context, 8, hearth - 5, 16, 2, "#6b4629");
                paintBlock(context, 5, hearth - 3, 2, 3, "#a8713f");
                paintBlock(context, 25, hearth - 3, 2, 3, "#a8713f");
            }
            onDrawn: context => {
                const layers = [["#e2412c", 1, 11], ["#ff7a2c", 0.76, 9], ["#ffb347", 0.52, 6], ["#fff1b8", 0.28, 3]];
                for (const [ink, height, half] of layers) {
                    for (let x = -half; x <= half; x++) {
                        const taper = Math.pow(1 - Math.abs(x) / (half + 1), 0.8);
                        const flicker = 0.72 + 0.28 * Math.sin(time * 0.55 + x * 0.9) * Math.sin(time * 0.31 + x * 1.7);
                        const tall = Math.round(blaze * height * taper * flicker * (0.75 + agitation * 0.4));
                        paintBlock(context, centre + x, hearth - 4 - tall, 1, tall, ink);
                    }
                }
                for (let index = 0; index < 22; index++) {
                    const ember = drop(index, 1.1);
                    const y = hearth - ember.y;
                    if (y > 0)
                        paintPixels(context, centre + Math.round((ember.x - centre) * (0.4 + ember.y / rows) + 3 * Math.sin(time * 0.09 + index)), y, 1, ember.grain > 0.5 ? "#ffb347" : "#ff6a2c");
                }
                const visit = patrol(18, 0.32);
                const fox = foxFrames[Math.floor(time / 4) % foxFrames.length];
                const floor = upper.bottom - 3;
                paintBlock(context, 0, floor, columns, 6, "#2c2118");
                paintSprite(context, visit.back ? mirrored(fox) : fox, visit.x, floor - fox.length, { "o": "#e8702a", "w": "#ffe8d0", "k": "#2b1a16", "e": "#1a1014" });
            }
        }
    }

    Override {
        slot: "overview.realm"

        Quest {
            seed: 20
            lakes: 0.95
            deep: "#0e2230"
            water: "#1c3d50"
            foam: "#8fb8c4"
            shore: "#5f5236"
            land: "#2f4430"
            grove: "#26392a"
            hill: "#3b5439"
            trail: "#8f6b43"
            plank: "#553722"
            flora: [{ art: Flora.pine, inks: { "h": "#5a8a5a", "g": "#3b6644", "G": "#264a34", "t": "#3a2618" } }, { art: Flora.pine, inks: { "h": "#4d7a50", "g": "#315a3d", "G": "#1f402e", "t": "#3a2618" } }, { art: Flora.bush, inks: { "h": "#5f8a55", "g": "#416845", "G": "#2c4d35", "t": "#5a3a22" } }]
            landmarks: [{ art: Flora.tent, inks: { "h": "#ffb25e", "g": "#e0813a", "G": "#a8562a", "k": "#3a1f12" }, many: 5 }]
            hero: theme.foxFrames
            heroInks: ({ "o": "#f07a30", "w": "#ffe8d0", "k": "#2b1a16", "e": "#1a1014" })
            heroColor: "#f07a30"
        }
    }

    scene: Blaze {
        function paintNight(context) {
            for (let index = 0; index < 9; index++) {
                const twinkling = (time + index * 9) % 50 < 6;
                paintPixels(context, Math.floor(scatter(index + 7) * columns), Math.floor(scatter(index + 31) * 9), 1, twinkling ? Style.text : Style.track);
            }
            for (let x = 0; x < columns; x++) {
                const glow = asleep ? 0 : 0.75 - Math.abs(x - hearth) / (reach * 2.6);
                for (let y = rows - 2; y < rows; y++)
                    paintPixels(context, x, y, 1, glow > dither(x, y) ? embers[0] : blend(Style.card, Style.track, 0.7));
            }
        }

        function paintCat(context) {
            const fur = { "#": "#2e2733", "e": "#ffd75e" };
            const rim = asleep ? "#5a5060" : blend(Qt.color("#2e2733"), tint, 0.6);
            if (asleep) {
                const curled = PixelArt.sleepingCat[0];
                paintSprite(context, curled, 14, rows - 1 - curled.length, fur, rim);
                paintSnore(context, 28, rows - 11);
                return;
            }
            const frame = time % 46 < 3 ? 2 : Math.floor(time / 7) % 2;
            const cat = PixelArt.cat[frame];
            paintSprite(context, cat, 10, rows - 1 - cat.length, fur, rim);
        }

        onDrawn: context => {
            paintNight(context);
            paintFire(context);
            paintCat(context);
        }
    }
}
