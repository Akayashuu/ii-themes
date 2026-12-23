import QtQuick
import qs.modules.kit.core
import qs.modules.kit.machines
import qs.modules.kit.overview

Theme {
    id: theme
    card: "#0a0f22"
    accent: "#6f8dff"
    text: "#f3f4fa"
    focalHeight: 140
    alert: "#ff7480"
    positive: "#5be58a"

    readonly property var tricolour: ["#2f55e8", "#e8ecff", "#ef4135"]
    readonly property var riverboat: [
        "........gggggggggggggggg.......",
        ".......wgwgwgwgwgwgwgwgww......",
        "rwwwwwwwwwwwwwwwwwwwwwwwwwwwwww",
        ".bbbbbbbbbbbbbbbbbbbbbbbbbbbbb.",
        "..bbbbbbbbbbbbbbbbbbbbbbbbbbb.."
    ]

    skin: Skin {
        frame: theme.tricolour
        plate: "#17317f"
        edge: "#3f9a70"
        ink: "#ffffff"
        dim: "#b9c8f5"
        glow: "#ffd45e"
        sky: "#ffffff"
        skyDim: "#c9d3f2"
        skyShade: Qt.alpha("#050816", 0.85)
        padding: 12
        clearing: 238
        words: ({
            music: Lang.tr("Song"),
            day: Lang.tr("The day"),
            tasks: Lang.tr("Now showing"),
            promethee: Lang.tr("At work"),
            level: Lang.tr("Floor"),
            apps: Lang.tr("Today's squad"),
            crypto: Lang.tr("Paris stock exchange"),
            coins: Lang.tr("Market of the day"),
            portfolio: Lang.tr("Nest egg")
        })
    }

    component Firework: PixelScene {
        id: rocket
        required property World town
        required property int shell
        readonly property int cycle: 34
        readonly property int clock: time + shell * 14
        readonly property int salvo: Math.floor(clock / cycle) * 5 + shell * 40
        width: 84
        height: 126
        x: town.snap(Math.max(0, Math.min(town.width - width, town.tower - width / 2 + (shell % 2 ? 1 : -1) * (36 + scatter(salvo) * 84))))
        y: 33 + town.snap(scatter(salvo + 9) * 30)
        interval: 120
        visible: !town.asleep
        vitals: town.vitals
        onDrawn: context => {
            const age = clock % cycle;
            if (age < 8) {
                paintBlock(context, 14, rows - (rows - 14) * age / 8, 1, 3, "#ffe9a8");
                return;
            }
            const strength = Math.max(0, 1 - (age - 8) / 20);
            for (let ray = 0; ray < 16 && strength > 0; ray++) {
                for (let tail = 0; tail < 3; tail++) {
                    const distance = Math.max(0, Math.min(13, (age - 8) * 1.1) - tail * 2);
                    paintBlock(context, 14 + Math.cos(ray * Math.PI / 8) * distance, 14 + Math.sin(ray * Math.PI / 8) * distance + age * 0.08, 1, 1, Qt.alpha(["#7d9aff", "#ffffff", "#ff5a69"][(salvo + shell) % 3], strength * (1 - tail * 0.3)));
                }
            }
        }
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: paris
            readonly property bool measured: module === "machines"
            readonly property real quay: snap(measured ? height - 39 : Style.skin.clearing - 33)
            readonly property real peak: measured ? 69 : module === "promethee" ? 54 : 45
            readonly property int girders: Math.round((quay - peak) / 3)
            readonly property real tower: snap(measured ? width / stations - (stations > 1 ? 0 : 75) : width * (module === "promethee" ? 0.8 : 0.61))
            horizon: module === "crypto" ? 157 : quay - 36
            swing: module === "crypto" ? 62 : 0

            function girth(ascent) {
                return (25 * Math.pow(1 - ascent, 2.5) + 1) * Math.min(1, girders / 108 * 1.15);
            }

            PixelScene {
                id: capital
                anchors.fill: parent
                still: true
                vitals: paris.vitals
                cue: paris.outline
                onDrawn: context => {
                    paintSky(context);
                    paintStars(context, columns / 6, 5, paris.quay / 6);
                    paintRoofs(context, 40, 9, "#18224a", false);
                    paintRoofs(context, 0, 0, "#222e5e", true);
                    paintTower(context);
                    paintSeine(context);
                }

                function paintSky(context) {
                    const breadth = columns / 3;
                    for (let y = 0; y < paris.quay / 3; y += 2) {
                        const strength = 0.08 + 0.2 * Math.floor(y / paris.quay * 3 * 6) / 6;
                        theme.tricolour.forEach((ink, band) => paintBlock(context, Math.floor(band * breadth), y, Math.ceil(breadth), 2, blend(Style.card, faded(ink), strength)));
                        for (let seam = 1; seam < 3; seam++) {
                            for (let x = -8; x < 8; x++) {
                                const right = (x + 8) / 16 > dither(x + 8, y / 2);
                                paintBlock(context, Math.floor(seam * breadth) + x, y, 1, 2, blend(Style.card, faded(theme.tricolour[right ? seam : seam - 1]), strength));
                            }
                        }
                    }
                }

                function paintRoofs(context, seed, lift, wall, inhabited) {
                    const street = paris.quay / 3;
                    for (let x = 0, block = seed; x < columns; block++) {
                        const breadth = 9 + Math.floor(scatter(block + 5) * 7);
                        const tall = lift + (paris.module === "crypto" ? street - Math.round(paris.surfaceAt((x + breadth / 2) * 3) / 3) : 9 + Math.floor(scatter(block + 25) * 7));
                        const eaves = street - tall + 4;
                        paintBlock(context, x, eaves, breadth - 1, tall - 4, wall);
                        for (let slope = 0; slope < 4; slope++)
                            paintBlock(context, x + (slope < 2 ? 2 : 1), eaves - 4 + slope, breadth - (slope < 2 ? 5 : 3), 1, faded(blend(wall, "#8fa6e0", inhabited ? 0.5 - slope * 0.08 : 0.16)));
                        paintBlock(context, x + 2 + block % 3, eaves - 6, 2, 2, faded(inhabited ? "#a5584a" : wall));
                        if (inhabited) {
                            paintBlock(context, x, eaves, breadth - 1, 1, faded("#5b6ca8"));
                            for (let storey = eaves + 2; storey < street - 2; storey += 4) {
                                for (let pane = x + 1; pane < x + breadth - 2; pane += 3)
                                    paintBlock(context, pane, storey, 1, 2, scatter(pane * 7 + storey) < 0.5 && !asleep ? "#ffd98a" : "#131b3c");
                            }
                        }
                        x += breadth;
                    }
                }

                function paintTower(context) {
                    const axis = paris.tower / 3;
                    for (let step = 0; step < paris.girders; step++) {
                        const ascent = step / paris.girders;
                        const joist = ascent * 108;
                        const half = paris.girth(ascent);
                        const y = paris.quay / 3 - 1 - step;
                        const deck = joist >= 28 && joist < 31 || joist >= 54 && joist < 57 || joist >= 98 && joist < 100;
                        const lit = !asleep && ascent < level;
                        const metal = lit ? (stormy ? tint : "#f2b84b") : blend(Style.card, "#8b9ccf", 0.62);
                        const dark = blend(Style.card, metal, 0.6);
                        const reach = Math.round(half) + (deck ? 2 : 0);
                        const leg = Math.max(2, Math.round(half * 0.36));
                        for (let x = -reach; x <= reach; x++) {
                            const inside = Math.abs(x) < reach - leg - 1;
                            const arch = joist < 28 && inside && (joist < 20 || Math.abs(x) < (Math.sqrt(28 - joist) * 3 - 3) * paris.girders / 108);
                            if (!deck && (arch || joist >= 31 && joist < 54 && inside))
                                continue;
                            const rim = Math.abs(x) === reach || Math.abs(x) === reach - leg && joist < 54;
                            const brace = wrap(x + step, 4) === 0 || wrap(x - step, 4) === 0;
                            if (deck || rim || brace || half < 3)
                                paintPixels(context, axis + x, y, 1, deck || rim ? metal : dark);
                            else
                                paintPixels(context, axis + x, y, 1, blend(Style.card, metal, 0.22));
                        }
                    }
                }

                function paintSeine(context) {
                    const bank = paris.quay / 3;
                    paintBlock(context, 0, bank, columns, 2, faded("#6d7fb8"));
                    paintBlock(context, 0, bank + 2, columns, 1, "#2a3769");
                    paintBlock(context, 0, bank + 3, columns, rows - bank - 3, "#0c1536");
                    for (let arch = 4; arch < columns; arch += 12)
                        paintBlock(context, arch, bank + 1, 1, 2, "#18224a");
                    for (let index = 0; index < columns; index++) {
                        const golden = index % 3 === 0;
                        const x = Math.floor(golden ? paris.tower / 3 + (scatter(index) - 0.5) * 40 : scatter(index + 40) * columns);
                        paintPixels(context, x, bank + 4 + Math.floor(scatter(index + 90) * (golden ? 8 : Math.max(1, rows - bank - 4))), 2 + index % 4, blend("#0c1536", golden && !asleep ? (stormy ? tint : "#f2b84b") : "#7d9aff", 0.4));
                    }
                }
            }

            Repeater {
                model: 2
                delegate: Firework {
                    required property int index
                    town: paris
                    shell: index
                }
            }

            Repeater {
                model: paris.asleep ? 0 : 9
                delegate: Rectangle {
                    required property int index
                    readonly property real ascent: capital.scatter(index * 7 + Math.floor(paris.beat / 3)) * paris.vitals.level
                    x: paris.tower + Math.round((capital.scatter(index + paris.beat % 97) * 2 - 1) * paris.girth(ascent)) * 3
                    y: paris.quay - 3 - paris.snap(ascent * paris.girders * 3)
                    width: 3
                    height: 3
                    color: "#fffbe0"
                }
            }

            Rectangle {
                x: paris.tower
                y: paris.peak - 9
                width: 3
                height: 9
                color: paris.asleep ? Style.muted : paris.beat % 12 < 6 ? "#ffffff" : "#ff4658"
            }

            PixelSprite {
                pixelSize: 3
                x: paris.snap(paris.crossing(paris.travel * 1.5 + paris.width * 0.55, implicitWidth))
                y: paris.quay + (paris.measured ? 15 : 12)
                color: "#ffffff"
                inks: ({
                    "w": paris.asleep ? "#6f7894" : "#f3f4fa",
                    "g": paris.asleep ? "#2b3354" : "#ffd98a",
                    "b": paris.asleep ? "#39415e" : "#3a62f0",
                    "r": "#ef4135"
                })
                frames: [theme.riverboat]
            }
        }
    }

    component Enamel: Rectangle {
        property bool hot: false
        property int inset: 3
        color: hot ? "#7d1426" : Style.skin.plate
        border.width: inset
        border.color: hot ? "#ff7b87" : Style.skin.edge

        Rectangle {
            anchors.fill: parent
            anchors.margins: parent.inset + 1
            color: "transparent"
            border.width: 1
            border.color: Qt.alpha("#ffffff", 0.65)
        }
    }

    Override {
        slot: "kit.plate"

        Enamel {
            required property int place
            required property string title
        }
    }

    Override {
        slot: "kit.meter"

        Item {
            id: line
            required property real ratio
            required property color ink
            readonly property int stops: Math.max(2, Math.round(width / 17))

            Repeater {
                model: 2
                delegate: Rectangle {
                    required property int index
                    y: 3
                    width: line.width * (index ? Math.min(1, line.ratio) : 1)
                    height: 3
                    color: index ? line.ink : "#3f59ad"
                }
            }
            Repeater {
                model: line.stops
                delegate: Rectangle {
                    required property int index
                    readonly property bool served: line.ratio > 0 && index <= line.ratio * (line.stops - 1) + 0.01
                    x: Math.round(index * (line.width - width) / (line.stops - 1))
                    width: 9
                    height: 9
                    radius: 4.5
                    color: served ? "#ffffff" : Style.skin.plate
                    border.width: 2
                    border.color: served ? line.ink : "#6f87d6"
                }
            }
        }
    }

    Override {
        slot: "machines.popup"

        MachineStage {
            radius: 10

            MachineWorld {
                id: quarter
                implicitHeight: 432
                readonly property bool alone: Settings.values.layout === "rows" || Settings.values.machines.length < 2
                readonly property bool eastward: !alone && place % 2 === 1
                readonly property int breadth: alone ? 144 : 192

                Column {
                    x: quarter.eastward ? quarter.width - width - 15 : 15
                    y: 48
                    width: quarter.breadth
                    spacing: 3

                    PixelText {
                        x: quarter.eastward ? parent.width - width : 0
                        pixelSize: 6
                        shade: "#cc0a0f22"
                        color: quarter.tone(quarter.lead, "#ffffff")
                        text: quarter.lead.headline.value
                    }
                    KitLabel {
                        width: parent.width
                        horizontalAlignment: quarter.eastward ? Text.AlignRight : Text.AlignLeft
                        style: Text.Outline
                        styleColor: Style.skin.skyShade
                        text: `${quarter.lead.headline.unit} ${quarter.lead.caption}`
                    }
                }

                Column {
                    x: quarter.eastward ? quarter.width - width - 15 : 15
                    y: quarter.height - 48 - height
                    width: quarter.breadth
                    spacing: 4

                    Repeater {
                        model: [...quarter.others, ...quarter.disks]
                        delegate: Enamel {
                            id: address
                            required property var modelData
                            width: quarter.breadth
                            height: 30
                            inset: 2
                            hot: modelData.warning

                            KitLabel {
                                x: 9
                                y: 6
                                width: address.width - 24 - figures.width
                                elide: Text.ElideMiddle
                                font.pixelSize: quarter.alone ? 10 : 11
                                font.weight: Font.Bold
                                color: "#ffffff"
                                text: address.modelData.label
                            }
                            KitLabel {
                                id: figures
                                anchors.right: parent.right
                                anchors.rightMargin: 9
                                y: 6
                                font.pixelSize: quarter.alone ? 10 : 11
                                color: "#ffffff"
                                text: address.modelData.summary
                            }
                            Rectangle {
                                x: 9
                                y: parent.height - 9
                                width: parent.width - 18
                                height: 3
                                color: Qt.alpha("#ffffff", 0.2)

                                Rectangle {
                                    width: parent.width * Math.min(1, address.modelData.ratio)
                                    height: 3
                                    color: address.modelData.warning ? "#ffb3ba" : Style.skin.glow
                                }
                            }
                        }
                    }
                }

                PixelText {
                    x: 15
                    y: 15
                    text: quarter.machine.name
                    color: "#f3f4fa"
                }
                PixelText {
                    anchors.right: parent.right
                    anchors.rightMargin: 15
                    y: 15
                    color: "#f3f4fa"
                    text: quarter.asleep ? Lang.tr("paused") : quarter.machine.status
                }
            }
        }
    }

    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                if (lit) {
                    flame(context, centre, 12, 13, 14, ["#ef4135", "#f7f8ff", "#3f66f5"]);
                } else {
                    for (let line = 0; line < 8; line++)
                        paintPixels(context, centre + Math.round(Math.sin(line * 0.9) * 1.4), 11 - line, 1, over(Style.text, 0.75 - line * 0.08));
                }
                paintBlock(context, 5, 12, 13, 1, "#ffd45e");
                paintBlock(context, 6, 13, 11, 1, "#c9992e");
                paintBlock(context, 7, 14, 9, 1, "#ffd45e");
                paintBlock(context, 9, 15, 5, 1, "#c9992e");
                paintBlock(context, 7, 16, 9, 2, "#ffd45e");
            }
        }
    }

    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                disc(context, 9, (distance, angle) => distance > 8 ? (Math.floor((angle + 4) * 5 + Math.sin(time * 0.1)) % 2 ? "#c92f25" : "#ef4135") : distance > 7 ? "#ef4135" : distance > 5.9 ? "#ffffff" : "#2348d6");
                engrave(context, "#ffffff");
            }
        }
    }

    Override {
        slot: "bar.world"

        BarWorld {
            readonly property int tall: Math.min(76, lower.height - 8)
            readonly property int summit: lower.bottom - 2 - tall

            function girth(ascent) {
                return Math.max(1, Math.round(1 + 13 * Math.pow(1 - ascent, 2.4)));
            }

            onSettled: context => {
                sprinkle(context, 50, 5, over(Style.text, 0.4), Style.text);
                for (let line = 0; line < tall; line++) {
                    const ascent = 1 - line / tall;
                    const half = girth(ascent);
                    const y = summit + line;
                    if (ascent < 0.2) {
                        const leg = 5;
                        const inner = Math.max(0, half - leg);
                        paintPixels(context, centre - half, y, leg, "#c9913f");
                        paintPixels(context, centre + inner, y, leg, "#a87430");
                        continue;
                    }
                    for (let x = -half; x < half; x++)
                        paintPixels(context, centre + x, y, 1, (x + line) % 3 && (x - line) % 3 && half > 2 ? "#6e4b22" : x > 0 ? "#b98238" : "#dba64c");
                }
                for (const ascent of [0.2, 0.42, 0.72])
                    paintBlock(context, centre - girth(ascent) - 1, summit + Math.round(tall * (1 - ascent)), girth(ascent) * 2 + 2, 2, "#f0c069");
                paintBlock(context, 0, lower.bottom - 2, columns, 6, "#1f2b57");
            }
            onDrawn: context => {
                for (let index = 0; index < 26; index++) {
                    const ascent = scatter(index);
                    const half = girth(ascent);
                    if (scatter(index * 3 + Math.floor(time / 3)) > 0.62)
                        paintPixels(context, centre + Math.round((scatter(index + 40) - 0.5) * half * 2), summit + Math.round(tall * (1 - ascent)), 1, "#fff6c8");
                }
                for (let line = 0; line < 3; line++) {
                    for (let x = 0; x < 7; x++)
                        paintPixels(context, centre + 1 + x, summit - 5 + line + Math.round(0.7 * Math.sin(x - time * 0.35)), 1, x < 2 ? "#2f55e8" : x < 5 ? "#f3f4fa" : "#ef4135");
                }
                paintBlock(context, centre, summit - 6, 1, 7, "#f0c069");
                for (let rocket = 0; rocket < 3; rocket++) {
                    const age = wrap(time + rocket * 17, 51);
                    const round = Math.floor((time + rocket * 17) / 51);
                    const x = 7 + Math.floor(scatter(round * 3 + rocket) * 18);
                    const y = upper.top + 10 + Math.floor(scatter(round * 5 + rocket) * Math.max(4, upper.height - 26));
                    const ink = tricolour[(round + rocket) % 3];
                    if (age < 14) {
                        paintBlock(context, x, upper.bottom - Math.round((upper.bottom - y) * age / 14), 1, 3, "#ffe9ae");
                        continue;
                    }
                    const bloom = Math.min(11, (age - 14) * 0.9);
                    if (age > 40)
                        continue;
                    for (let spark = 0; spark < 16; spark++) {
                        const angle = spark * Math.PI / 8;
                        for (const part of [1, 0.62])
                            paintPixels(context, Math.round(x + Math.cos(angle) * bloom * part), Math.round(y + Math.sin(angle) * bloom * part + (age - 14) * 0.12), 1, Qt.alpha(part === 1 ? ink : "#ffffff", age > 32 ? 0.4 : 1));
                    }
                }
            }
        }
    }

    Override {
        slot: "overview.realm"

        Quest {
            seed: 5
            lakes: 0.95
            deep: "#2c62a8"
            water: "#4a8fd0"
            foam: "#e9f6ff"
            shore: "#ecdba8"
            land: "#9cc06a"
            grove: "#84ad58"
            hill: "#b9d684"
            trail: "#efe0b4"
            plank: "#17317f"
            flora: [{ art: Flora.rows, inks: { "g": "#a98be0", "G": "#8564c4", "s": "#5f8a4a" } }, { art: Flora.rows, inks: { "g": "#ffd45e", "G": "#e0a93a", "s": "#6f9a4a" } }, { art: Flora.tree, inks: { "h": "#a8d07a", "g": "#74a855", "G": "#4f8542", "t": "#5a3a22" } }, { art: Flora.rows, inks: { "g": "#7fae56", "G": "#5c8a40", "s": "#8a6a42" } }]
            landmarks: [{ art: Flora.tower, inks: { "g": "#5b4a44", "h": "#7d675d" }, many: 4 }]
            hero: Flora.cat
            heroInks: ({ "#": "#2f55e8", "e": "#ffffff", "k": "#0a0f22", "o": "#ef4135", "w": "#ef4135" })
            heroColor: "#2f55e8"
            heroShine: "#8fa8ff"
            heroFlipped: true
        }
    }

    scene: PixelScene {
        readonly property int ground: rows - 2
        readonly property int towerHeight: 23
        readonly property int tower: 45
        readonly property var rockets: ["#4f74ff", "#ffffff", "#ff4658"]

        function paintTower(context) {
            for (let step = 0; step < towerHeight; step++) {
                const ascent = step / towerHeight;
                const half = 9 * Math.pow(1 - ascent, 2.3) + 0.4;
                const y = ground - 1 - step;
                const deck = step === 6 || step === 12;
                const lit = !asleep && ascent < level;
                const iron = lit ? (stormy ? tint : "#f2b84b") : blend(Style.card, Style.muted, 0.55);
                for (let x = -Math.round(half) - (deck ? 1 : 0); x <= Math.round(half) + (deck ? 1 : 0); x++) {
                    const legs = step < 5 && Math.abs(x) < 5.5 - step * 0.9;
                    const lattice = !deck && Math.abs(x) < half - 1.2 && (x + step) % 2 !== 0;
                    if (legs || lattice)
                        continue;
                    const sparkling = lit && Math.random() < 0.03 + agitation * 0.25;
                    paintPixels(context, tower + x, y, 1, sparkling ? "#fffbe0" : iron);
                }
            }
            if (!asleep)
                paintPixels(context, tower, ground - towerHeight - 1, 1, time % 10 < 5 ? "#ffffff" : tint);
        }

        function paintFlag(context) {
            paintBlock(context, 6, 6, 1, ground - 6, Style.muted);
            for (let x = 0; x < 18; x++) {
                const wave = asleep ? Math.round(x * 0.25) : Math.round(Math.sin(x * 0.4 - time * (0.2 + agitation * 0.4)) * (x / 13));
                paintBlock(context, 7 + x, 7 + wave, 1, 9, faded(["#2f55e8", "#f6f6f6", "#ef4135"][Math.floor(x / 6)]));
            }
        }

        function paintFireworks(context) {
            const cycle = 34 - Math.round(agitation * 16);
            for (let shell = 0; shell < 3; shell++) {
                const clock = time + shell * 13;
                const age = clock % cycle;
                const seed = Math.floor(clock / cycle) + shell * 40;
                const x = 62 + scatter(seed) * 22;
                const y = 5 + scatter(seed + 9) * 8;
                const ink = rockets[(seed + shell) % 3];
                if (age < 8) {
                    paintBlock(context, x, ground - (ground - y) * age / 8, 1, 2, "#ffe9a8");
                    continue;
                }
                const spread = (age - 8) * 0.6;
                const strength = Math.max(0, 1 - (age - 8) / 16);
                for (let ray = 0; ray < 12 && strength > 0; ray++) {
                    const angle = ray * Math.PI / 6;
                    for (let tail = 0; tail < 2; tail++) {
                        const distance = Math.max(0, Math.min(8, spread) - tail * 1.5);
                        paintBlock(context, x + Math.cos(angle) * distance, y + Math.sin(angle) * distance + age * 0.06, 1, 1, blend(Style.card, ink, strength * (1 - tail * 0.4)));
                    }
                }
            }
        }

        onDrawn: context => {
            paintStars(context, 12, 5, 12);
            if (!asleep)
                paintFireworks(context);
            paintBlock(context, 0, ground, columns, 2, Style.track);
            paintFlag(context);
            paintTower(context);
            if (asleep)
                paintSnore(context, 52, 6);
        }
    }
}
