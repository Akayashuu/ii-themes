import QtQuick
import qs.modules.kit.core
import qs.modules.kit.machines
import qs.modules.kit.overview
import qs.modules.kit.themes.grok

Theme {
    id: theme
    card: "#050505"
    accent: "#e8e8e8"
    text: "#f5f5f5"
    focalHeight: 108

    property color beam: "#ffffff"
    property color seam: "#3a3a3a"
    property real pallor: 1
    property var crew: ({ "#": "#8a8a8a", "w": "#f5f5f5", "k": "#1c1c1c", "g": "#ffffff" })

    readonly property var astronautFrames: [
        [
            "...wwwww...",
            "..wkkkkkw..",
            "..wkkkgkw..",
            "..wkkkkkw..",
            "...wwwww..w",
            ".#wwwwwwww.",
            "w#wwkkkww..",
            ".#wwwwwww..",
            "...ww.ww...",
            "...ww.www.."
        ],
        [
            "...wwwww...",
            "..wkkkkkw..",
            "..wkkkgkw..",
            "..wkkkkkw..",
            "w..wwwww...",
            ".#wwwwwww..",
            ".#wwkkkwww.",
            ".#wwwwwww.w",
            "...ww.ww...",
            "..www.ww..."
        ]
    ]

    readonly property var landerFrame: [
        ".........r..........",
        ".........d..........",
        "......dd.d..........",
        ".....wwwwwwww.......",
        "....wwwkkwwwws......",
        "....wwkkkkwwss......",
        "....wwwkkwwwss......",
        ".....wwwwwwws.......",
        "...ddddddddddddd....",
        "...swwswwswwswws....",
        "...swwswwswwswws....",
        "...ddddddddddddd....",
        "..d.d...ddd...d.d...",
        ".d..d..d...d..d..d..",
        ".d.d.............dd.",
        "ddd...............dd"
    ]

    skin: Skin {
        plate: "#e0050505"
        edge: "#3a3a3a"
        ink: "#ffffff"
        dim: "#9a9a9a"
        glow: "#ffffff"
        sky: "#ffffff"
        skyDim: "#b8b8b8"
        skyShade: "#cc000000"
        words: ({
            locked: Lang.tr("Crew asleep"),
            session: Lang.tr("Event horizon"),
            polkit: Lang.tr("Airlock"),
            gallery: Lang.tr("Observatory"),
            assistant: Lang.tr("Houston"),
            music: Lang.tr("Frequency"),
            day: Lang.tr("Rotation"),
            tasks: Lang.tr("Objectives"),
            promethee: Lang.tr("Horizon"),
            level: Lang.tr("Orbit"),
            apps: Lang.tr("Absorbed matter"),
            crypto: Lang.tr("Singularity"),
            coins: Lang.tr("Celestial bodies"),
            portfolio: Lang.tr("Total mass")
        })
    }

    Override {
        slot: "kit.wallpaper"

        World {
            id: frontier
            readonly property real holeX: width * 0.6
            readonly property real holeY: height * 0.4
            horizon: height * 0.86
            swing: 54

            PixelScene {
                anchors.fill: parent
                interval: 400
                vitals: frontier.vitals
                onDrawn: context => {
                    paintStars(context, Math.round(columns * 1.1), 11, frontier.horizon / pixelSize);
                    for (let index = 0; index < 9; index++) {
                        const x = Math.floor(scatter(index + 300) * columns);
                        const y = Math.floor(scatter(index + 340) * rows * 0.7);
                        const gleam = blend("#000000", tint, 0.35 + 0.45 * Math.abs(Math.sin(time * 0.05 + index)));
                        paintPixels(context, x - 1, y, 3, gleam);
                        paintBlock(context, x, y - 1, 1, 3, gleam);
                    }
                }
            }

            Accretion {
                anchors.fill: parent
                tint: frontier.stormy ? Style.alert : Style.accent
                centre: Qt.vector2d(Math.round(frontier.holeX / grain), Math.round(frontier.holeY / grain))
                swirl: Math.floor(frontier.travel * 1.5) * 0.2 % (Math.PI * 2)
            }

            Repeater {
                model: 9
                delegate: Rectangle {
                    required property int index
                    readonly property real fall: frontier.wrap(frontier.travel * 0.012 + index / 9, 1)
                    readonly property real spin: fall * 7 + index * 2.4
                    readonly property real span: 470 * Math.pow(1 - fall, 0.8) + 90
                    x: frontier.snap(frontier.holeX + Math.cos(spin) * span)
                    y: frontier.snap(frontier.holeY + Math.sin(spin) * span / 5 + Math.cos(spin) * span * 0.12)
                    visible: Math.sin(spin) > 0 || span > 200
                    width: index % 3 ? 3 : 6
                    height: 3
                    color: index % 2 ? "#ffffff" : "#b8b8b8"
                }
            }

            PixelScene {
                anchors.fill: parent
                still: true
                vitals: frontier.vitals
                cue: frontier.outline
                onDrawn: context => {
                    const ridge = x => rows * 0.79 - 5 * Math.sin(x * 0.03 + 1) - 3 * Math.sin(x * 0.081) - 2 * Math.abs(Math.sin(x * 0.21));
                    for (let x = 0; x < columns; x++) {
                        const top = Math.round(ridge(x));
                        paintBlock(context, x, top, 1, rows - top, "#0c0c0c");
                        paintPixels(context, x, top, 1, ridge(x + 2) > ridge(x) ? "#4a4a4a" : "#242424");
                    }
                    const dusts = ["#b4b4b4", "#8a8a8a", "#646464", "#464646", "#303030", "#202020", "#161616"];
                    const surfaces = Array.from({ length: columns }, (unused, x) => Math.round(frontier.surfaceAt(x * pixelSize) / pixelSize));
                    surfaces.forEach((top, x) => {
                        paintPixels(context, x, top, 1, "#f0f0f0");
                        for (let y = top + 1; y < rows; y++)
                            paintPixels(context, x, y, 1, dusts[Math.min(6, Math.floor((y - top) / 4 + dither(x, y) * 1.3))]);
                    });
                    for (let crater = 0; crater < columns / 10; crater++) {
                        const middle = Math.floor(scatter(crater + 5) * columns);
                        const breadth = 2 + Math.floor(scatter(crater + 40) * 8);
                        const line = (surfaces[middle] ?? 0) + 3 + Math.floor(scatter(crater + 90) * 12);
                        paintBlock(context, middle - breadth, line, breadth * 2, 1, "#161616");
                        paintBlock(context, middle - breadth + 1, line + 1, breadth * 2 - 2, 1, "#2a2a2a");
                        paintBlock(context, middle - breadth + 1, line + 2, breadth * 2 - 2, 1, "#c4c4c4");
                    }
                }
            }

            PixelSprite {
                readonly property real plot: frontier.width * 0.17
                pixelSize: 3
                frames: [theme.landerFrame]
                inks: ({ "w": "#f0f0f0", "s": "#a8a8a8", "d": "#565656", "k": "#141414", "r": frontier.beat % 16 < 5 ? "#ffffff" : "#4a4a4a" })
                x: frontier.snap(plot)
                y: frontier.snap(frontier.surfaceAt(plot + 30)) + 3 - implicitHeight
            }

            PixelSprite {
                readonly property real path: frontier.crossing(frontier.travel * 1.1 + frontier.width * 0.42, 60)
                pixelSize: 3
                interval: 700
                frames: theme.astronautFrames
                inks: theme.crew
                x: frontier.snap(path)
                y: frontier.snap(frontier.surfaceAt(path + 16) - 32 - 21 * Math.abs(Math.sin(path * 0.035)))
            }

            Item {
                readonly property real streak: frontier.beat % 160
                visible: streak < 16
                x: frontier.snap(frontier.width * (0.1 + 0.3 * (Math.floor(frontier.beat / 160) % 3)) + streak * 18)
                y: frontier.snap(24 + streak * 6)

                Repeater {
                    model: 8
                    delegate: Rectangle {
                        required property int index
                        x: -index * 9
                        y: -index * 3
                        width: 9
                        height: 3
                        color: Qt.alpha("#ffffff", 1 - index / 8)
                    }
                }
            }
        }
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: abyss
            readonly property bool vast: module === "machines"
            horizon: vast ? 236 : module === "promethee" ? 184 : 172
            swing: vast ? 26 : module === "promethee" ? 24 : 74

            PixelScene {
                anchors.fill: parent
                interval: 400
                vitals: abyss.vitals
                onDrawn: context => paintStars(context, Math.round(columns * 0.6), 11, abyss.horizon / pixelSize)
            }

            PixelScene {
                width: abyss.width
                height: 240
                vitals: abyss.vitals
                interval: 150
                readonly property int core: abyss.vast ? 16 : 10
                readonly property int centreX: Math.round(abyss.vast ? columns / 2 : columns - (abyss.module === "crypto" ? 52 : 24))
                readonly property int centreY: abyss.vast ? 47 : 36
                readonly property int brink: Math.round(core * 1.25)
                readonly property int reach: Math.round(abyss.vast ? columns * (0.36 + level * 0.18) : 28 + level * 14)
                readonly property real tilt: abyss.vast ? 6.4 : 5.2
                readonly property var halo: {
                    const cells = [];
                    const depth = Math.max(core + 6, Math.ceil(reach / tilt));
                    for (let y = -depth; y <= depth; y++) {
                        for (let x = -reach; x <= reach; x++) {
                            const round = Math.hypot(x, y);
                            const tilted = Math.hypot(x, y * tilt);
                            const front = tilted > brink && tilted < reach && (y >= 0 || round > core);
                            const arch = round > core && round < core + 6 ? 1 - (round - core) / 7 : 0;
                            if (round <= core && !(front && y > 0))
                                continue;
                            const glow = front ? 1.15 * (1 - Math.sqrt((tilted - brink) / (reach - brink))) + 0.12 : 0;
                            if (glow > 0.05 || arch > 0)
                                cells.push([centreX + x, centreY + y, Math.max(glow, arch) * (front ? 1 - x / reach * 0.35 : 0.85), Math.atan2(front ? y * tilt : y, x) * 2 + (front ? tilted * 0.3 : 0)]);
                        }
                    }
                    return cells;
                }
                onDrawn: context => {
                    const swirl = abyss.travel * 0.3;
                    const tones = [0.14, 0.34, 0.62, 1].map(strength => blend("#000000", tint, strength));
                    const lit = [[], [], [], []];
                    for (const [x, y, glow, phase] of halo) {
                        const strength = Math.floor(glow * (0.66 + 0.34 * Math.sin(phase - swirl)) * 4 + dither(x, y) - 0.2);
                        if (strength > 0)
                            lit[Math.min(3, strength - 1)].push([x, y]);
                    }
                    paintDisc(context, centreX, centreY, core, "#000000");
                    lit.forEach((cells, index) => {
                        context.fillStyle = tones[index];
                        for (const [x, y] of cells)
                            context.fillRect(x * 3, y * 3, 3, 3);
                    });
                }
            }

            PixelScene {
                anchors.fill: parent
                still: true
                vitals: abyss.vitals
                cue: abyss.outline
                onDrawn: context => {
                    const dusts = ["#8a8a8a", "#5a5a5a", "#383838", "#222222", "#121212"];
                    const surfaces = Array.from({ length: columns }, (unused, x) => Math.round(abyss.surfaceAt(x * pixelSize) / pixelSize));
                    surfaces.forEach((top, x) => {
                        paintBlock(context, x, top, 1, rows - top, "#050505");
                        paintPixels(context, x, top, 1, blend("#050505", tint, 0.95));
                        for (let y = top + 1; y < Math.min(rows, top + 22); y++) {
                            const layer = Math.floor((y - top) / 4 + dither(x, y) * 1.2);
                            if (layer < dusts.length)
                                paintPixels(context, x, y, 1, dusts[layer]);
                        }
                    });
                    for (let crater = 0; crater < columns / 11; crater++) {
                        const middle = Math.floor(scatter(crater + 5) * columns);
                        const breadth = 2 + Math.floor(scatter(crater + 40) * 5);
                        const line = (surfaces[middle] ?? 0) + 3 + Math.floor(scatter(crater + 90) * 7);
                        paintBlock(context, middle - breadth, line, breadth * 2, 1, "#161616");
                        paintBlock(context, middle - breadth + 1, line + 1, breadth * 2 - 2, 1, "#2a2a2a");
                        paintBlock(context, middle - breadth + 1, line + 2, breadth * 2 - 2, 1, "#a0a0a0");
                    }
                }
            }

            PixelSprite {
                readonly property real path: abyss.crossing(abyss.travel * 1.1 + abyss.width * 0.35, 60)
                pixelSize: 3
                interval: 700
                frames: theme.astronautFrames
                inks: ({ "#": "#8a8a8a", "w": abyss.asleep ? "#777777" : "#f5f5f5", "k": "#1c1c1c", "g": abyss.asleep ? "#1c1c1c" : "#ffffff" })
                x: abyss.snap(path)
                y: abyss.snap(abyss.surfaceAt(path + 16) - 32 - 14 * Math.abs(Math.sin(path * 0.045)))
            }
        }
    }

    Override {
        slot: "kit.plate"

        Rectangle {
            required property int place
            required property bool hot
            required property string title
            color: Style.skin.plate

            Rectangle {
                width: parent.width
                height: 1
                color: Style.skin.edge
            }
            Rectangle {
                width: 24
                height: 2
                color: parent.hot ? Style.alert : theme.beam
            }
        }
    }

    Override {
        slot: "kit.meter"

        Item {
            id: ray
            required property real ratio
            required property color ink

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 1
                color: theme.seam
            }
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.round(parent.width * ray.ratio)
                height: 3
                color: ray.ink
            }
            Rectangle {
                x: Math.round((parent.width - width) * ray.ratio)
                anchors.verticalCenter: parent.verticalCenter
                width: 3
                height: 9
                color: ray.ink
            }
        }
    }

    Override {
        slot: "notices.emblem"

        Capture {
            pallor: theme.pallor
        }
    }

    Override {
        slot: "indicators.scene"

        Well {
            pallor: theme.pallor
        }
    }

    Override {
        slot: "assistant.signal"

        Transmission {
            crew: theme.crew
        }
    }

    Override {
        slot: "capture.frame"

        Telescope {}
    }

    Override {
        slot: "cheatsheet.map"

        Constellation {}
    }

    Override {
        slot: "gallery.frame"

        Viewport {}
    }

    Override {
        slot: "lock.scene"

        Slumber {
            crew: theme.crew
            frames: theme.astronautFrames
            lander: theme.landerFrame
            pallor: theme.pallor
        }
    }

    Override {
        slot: "session.stage"

        Collapse {
            crew: theme.crew
            frames: theme.astronautFrames
            pallor: theme.pallor
        }
    }

    Override {
        slot: "machines.popup"

        MachineStage {
            radius: 0

            MachineWorld {
                id: probe
                implicitHeight: 292 + readings.length * 29

                PixelText {
                    x: 18
                    y: 16
                    text: probe.machine.name
                }
                PixelText {
                    anchors.right: parent.right
                    anchors.rightMargin: 18
                    y: 16
                    color: Style.skin.skyDim
                    text: probe.asleep ? Lang.tr("signal lost") : probe.machine.status
                }
                PixelText {
                    id: mass
                    x: 18
                    y: 42
                    pixelSize: 4
                    color: probe.tone(probe.lead, theme.beam)
                    shade: Style.skin.skyShade
                    text: probe.lead.headline.value
                }
                KitLabel {
                    anchors.left: mass.right
                    anchors.leftMargin: 8
                    y: 58
                    color: Style.skin.skyDim
                    style: Text.Outline
                    styleColor: "#050505"
                    text: probe.lead.headline.unit
                }

                Column {
                    x: 18
                    y: 280
                    width: parent.width - 36
                    Repeater {
                        model: probe.readings
                        delegate: Item {
                            id: entry
                            required property var modelData
                            width: parent?.width ?? 0
                            height: 29
                            Rectangle {
                                width: parent.width
                                height: 1
                                color: theme.seam
                            }
                            Rectangle {
                                width: Math.round(parent.width * entry.modelData.ratio)
                                height: 1
                                color: probe.tone(entry.modelData, theme.beam)
                            }
                            KitLabel {
                                anchors.verticalCenter: parent.verticalCenter
                                color: Style.skin.dim
                                text: entry.modelData.label
                            }
                            KitLabel {
                                anchors.verticalCenter: parent.verticalCenter
                                x: 112
                                color: Style.neutral
                                text: probe.share(entry.modelData)
                            }
                            KitLabel {
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.right: parent.right
                                color: probe.tone(entry.modelData, theme.beam)
                                text: entry.modelData.summary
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
                const spin = time * 0.22;
                const strength = lit ? 1 : 0.9;
                const disk = front => {
                    for (const [reach, dim] of [[11, 0.45], [10, 0.8], [9, 1], [8, 0.9]]) {
                        for (let step = 0; step < 72; step++) {
                            const angle = step / 72 * Math.PI * 2;
                            if (Math.sin(angle) >= 0 !== front)
                                continue;
                            const heat = 0.5 + 0.5 * Math.cos(angle * 2 - spin * 2 + reach * 0.7);
                            const ink = over("#ffffff", strength * dim * (0.35 + heat * 0.65));
                            paintPixels(context, centre + Math.round(reach * Math.cos(angle)), middle + Math.round(reach * 0.24 * Math.sin(angle) - Math.cos(angle) * 2), 1, ink);
                        }
                    }
                };
                disk(false);
                disc(context, 7, (distance, angle, x, y) => {
                    const beam = 0.5 + 0.5 * Math.cos(angle * 2 + spin);
                    if (distance > 6.4)
                        return over("#ffffff", strength * (0.45 + beam * 0.55));
                    if (distance > 5.4)
                        return over("#ffffff", strength * (0.2 + (y < 0 ? 0.35 : 0.1) * beam));
                    return "#000000";
                });
                disk(true);
                if (lit) {
                    for (let index = 0; index < 5; index++) {
                        const fall = wrap(time * 0.035 + index / 5, 1);
                        const angle = index * 2.4 + fall * 4;
                        paintPixels(context, centre + Math.round((11 - fall * 4) * Math.cos(angle)), middle + Math.round((9 - fall * 2) * Math.sin(angle)), 1, over("#ffffff", 0.4 + fall * 0.6));
                    }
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
                            paintPixels(context, centre + Math.round(10.4 * Math.cos(angle)), middle + 1 + Math.round(4.6 * Math.sin(angle) - Math.cos(angle) * 2), 1, gleam ? "#ffffff" : front ? "#5c5c5c" : over("#ffffff", 0.55));
                    }
                };
                ring(false);
                disc(context, 7, (distance, angle, x, y) => x + y > 6 + dither(x + 8, y + 8) * 3 ? "#8b8b8b" : distance > 6.4 ? "#c4c4c4" : "#ffffff", centre, middle - 1);
                ring(true);
                engrave(context, "#000000", centre, middle - 1);
                for (const [x, y, phase] of [[2, 2, 0], [20, 16, 9], [3, 16, 17]])
                    paintPixels(context, x, y, 1, over("#ffffff", (time + phase) % 26 < 4 ? 1 : 0.35));
            }
        }
    }

    Override {
        slot: "bar.world"

        BarWorld {
            readonly property int hole: Math.min(9, Math.floor(lower.height / 5))

            onSettled: context => sprinkle(context, 90, 11, over("#ffffff", 0.45), "#ffffff")
            onDrawn: context => {
                for (let index = 0; index < 10; index++) {
                    const star = Math.floor(scatter(index + 31) * columns);
                    if (scatter(index + Math.floor(time / 7)) > 0.6)
                        paintPixels(context, star, Math.floor(scatter(index + 91) * rows), 1, "#ffffff");
                }
                const middle = lower.middle;
                for (let y = -hole * 2 - 4; y <= hole * 2 + 4; y++) {
                    for (let x = -centre; x < centre; x++) {
                        const distance = Math.sqrt(x * x + y * y);
                        const halo = distance > hole && distance < hole + 7 ? 1 - (distance - hole) / 7 : 0;
                        const tilt = y - x * 0.18;
                        const radius = Math.sqrt(x * x + tilt * tilt * 14);
                        const front = tilt >= 0 || distance > hole;
                        const swirl = 0.62 + 0.38 * Math.sin(Math.atan2(tilt * 3.7, x) * 3 - drift * 0.16 + radius * 0.5);
                        const disk = front && radius > hole + 1 && radius < 18 ? (1 - Math.abs(radius - hole - 4) / 12) * swirl : 0;
                        const light = Math.max(halo * 0.8, disk);
                        if (light > dither(x + 64, y + 64) * 0.9 + 0.08)
                            paintPixels(context, centre + x, middle + y, 1, light > 0.72 ? "#ffffff" : light > 0.4 ? "#c8c8c8" : "#7d7d7d");
                    }
                }
                const astronaut = theme.astronautFrames[Math.floor(time / 9) % theme.astronautFrames.length];
                const x = Math.round(centre - 5 + 8 * Math.sin(time * 0.03));
                const y = Math.round(upper.middle - 5 + Math.min(16, upper.height / 4) * Math.sin(time * 0.021));
                for (let step = 0; step <= 20; step++) {
                    const share = step / 20;
                    paintPixels(context, Math.round(centre + (x + 5 - centre) * share + 4 * Math.sin(share * 6 + time * 0.05) * (1 - share)), Math.round(upper.top + (y + 4 - upper.top) * share), 1, "#6f6f6f");
                }
                paintSprite(context, astronaut, x, y, { "#": "#8a8a8a", "w": "#f5f5f5", "k": "#1c1c1c", "g": "#ffffff" });
            }
        }
    }

    scene: PixelScene {
        property real turned: 0
        readonly property int horizon: 7

        function brightnessAt(x, y) {
            const distance = Math.hypot(x, y * 3.1);
            const reach = asleep ? 16 : 20 + level * 22;
            if (distance < 11 || distance > reach)
                return 0;
            const swirl = 0.5 + 0.5 * Math.sin(Math.atan2(y * 3.1, x) * 3 - turned + distance * 0.35);
            return (1 - (distance - 11) / (reach - 11)) * (0.55 + swirl * 0.75);
        }

        function paintDisk(context, front) {
            for (let y = front ? 0 : -13; y <= (front ? 13 : -1); y++) {
                for (let x = -44; x <= 44; x++) {
                    const strength = Math.floor(brightnessAt(x, y) * 4 + dither(x + 64, y + 32));
                    if (strength > 0)
                        paintPixels(context, 45 + x, 13 + y, 1, blend(Style.card, tint, Math.min(1, 0.12 + strength * 0.24)));
                }
            }
        }

        onAdvanced: turned += asleep ? 0.02 : 0.12 + agitation * 0.9
        onDrawn: context => {
            paintStars(context, 26, 11);
            paintDisk(context, false);
            paintDisc(context, 45, 13, horizon + 1, blend(Style.card, tint, 0.9));
            paintDisc(context, 45, 13, horizon, "#000000");
            paintDisk(context, true);
            if (asleep)
                paintSnore(context, 56, 5);
        }
    }

    Override {
        slot: "overview.realm"

        Orbit {
            id: maelstrom
            tracers: ["#ffffff", "#9a9a9a", "#5a5a5a"]
            heart: Component {
                Vortex {
                    girth: 38 * maelstrom.unit
                    lift: maelstrom.eye
                    pallor: 1
                }
            }
        }
    }
}
