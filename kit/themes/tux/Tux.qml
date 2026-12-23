import QtQuick
import qs.modules.kit.core
import qs.modules.kit.crypto
import qs.modules.kit.machines
import qs.modules.kit.overview
import qs.modules.kit.promethee

Theme {
    id: theme
    card: "#0a1018"
    accent: "#5fe0c0"
    text: "#eaf2f7"
    focalHeight: 150
    skyline: 0.8

    readonly property var penguinFrames: [
        [
            "...####...",
            "..######..",
            "..#e##e#..",
            "..##oo##..",
            "..#oooo#..",
            ".##wwww##.",
            "##wwwwww##",
            "##wwwwww##",
            "#.wwwwww.#",
            "..wwwwww..",
            "...wwww...",
            ".ooo..oo.."
        ],
        [
            "...####...",
            "..######..",
            "..#e##e#..",
            "..##oo##..",
            "..#oooo#..",
            ".##wwww##.",
            "##wwwwww##",
            "##wwwwww##",
            "#.wwwwww.#",
            "..wwwwww..",
            "...wwww...",
            "..oo..ooo."
        ]
    ]

    skin: Skin {
        plate: "#e605080c"
        edge: "#2a3a48"
        sky: "#f4fbff"
        skyDim: "#b9ccd8"
        skyShade: "#b3000000"
        words: ({
            music: "Radio Tux",
            day: "uptime",
            tasks: "todo.txt",
            promethee: "focus.service",
            level: Lang.tr("level"),
            apps: Lang.tr("processes"),
            crypto: "crypto.target",
            coins: Lang.tr("prices"),
            portfolio: "/mnt/coffre"
        })
    }

    component Log: KitLabel {
        font.pixelSize: 12
        color: "#dfe7ee"
    }

    component Entry: Column {
        id: entry
        property string state: "  OK  "
        property color light: "#5fe06f"
        property string message
        property real ratio: -1
        property string value
        property color ink: Style.neutral
        width: parent.width
        spacing: 2
        Row {
            Log {
                text: "["
            }
            Log {
                font.weight: Font.Bold
                color: entry.light
                text: entry.state
            }
            Log {
                width: entry.width - x
                elide: Text.ElideRight
                text: `] ${entry.message}`
            }
        }
        Log {
            visible: entry.ratio >= 0
            color: entry.ink
            text: `         ${"█".repeat(Math.round(Math.max(0, Math.min(1, entry.ratio)) * 14)).padEnd(14, "░")} ${entry.value}`
        }
    }

    component Kernel: Log {
        property real stamp
        property string message
        color: Style.muted
        text: `[${stamp.toFixed(6).padStart(12)}] ${message}`
    }

    component Login: Log {
        property string host
        property int beat
        text: `${host} login: ${beat % 12 < 7 ? "_" : ""}`
    }

    component Footer: Item {
        property string hint
        property string action
        width: parent.width
        height: 15
        Log {
            color: Style.muted
            text: hint
        }
        Log {
            anchors.right: parent.right
            color: Style.accent
            text: action
        }
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: antarctica
            readonly property int shore: vista ? height - 12 : module === "machines" ? 118 : Style.skin.clearing - 4
            readonly property int depth: module === "machines" ? 18 : 24
            horizon: module === "machines" ? 86 : module === "promethee" ? 176 : 152
            swing: module === "machines" ? 34 : module === "promethee" ? 24 : 78

            function slopeAt(x) {
                return Math.atan2(surfaceAt(x + 12) - surfaceAt(x - 12), 24) * 180 / Math.PI;
            }

            PixelScene {
                width: parent.width
                height: antarctica.vista ? 270 : 132
                interval: 150
                vitals: antarctica.vitals
                onDrawn: context => {
                    const swell = rows / 32;
                    const inks = [tint, "#9a6bff"].map(tone => [1, 2, 3, 4].map(shade => blend(Style.card, tone, shade * 0.17)));
                    paintStars(context, Math.round(columns / 5), 17, rows * 0.7);
                    for (let x = 0; x < columns; x++) {
                        const crest = (4 + 3 * Math.sin(x * 0.05 + time * 0.04) + 2 * Math.sin(x * 0.14 - time * 0.06)) * swell;
                        const vigour = Math.max(0, Math.min(1, antarctica.levelAt(x * pixelSize)));
                        const reach = (asleep ? 4 : 7 + vigour * 13 + 3 * Math.sin(x * 0.37 + time * 0.1)) * swell;
                        const violet = !asleep && !stormy ? 0.55 : 2;
                        for (let y = Math.max(0, Math.floor(crest)); y < Math.min(rows, crest + reach); y++) {
                            const fall = (y - crest) / reach;
                            const shade = Math.floor((1 - fall) * 3 + dither(x, y));
                            if (shade > 0)
                                paintPixels(context, x, y, 1, inks[fall > violet ? 1 : 0][Math.min(3, shade - 1)]);
                        }
                    }
                }
            }

            PixelScene {
                anchors.fill: parent
                still: true
                vitals: antarctica.vitals
                cue: antarctica.outline
                onDrawn: context => {
                    const night = "#05080c";
                    const strata = ["#eefaff", "#c4e2f0", "#8fbcd4", "#5a88a6", "#33566f", "#1b3141"].map(ink => faded(ink));
                    for (let x = 0; x < columns; x++) {
                        const top = Math.round(antarctica.surfaceAt(x * pixelSize) / pixelSize);
                        const floor = Math.max(top + antarctica.depth / pixelSize, antarctica.shore / pixelSize);
                        for (let y = top; y < floor + 4; y++) {
                            const buried = (y - top) / (floor - top + 2) * strata.length;
                            const layer = Math.floor(buried + dither(x, y) * 0.9 - 0.2);
                            paintPixels(context, x, y, 1, y === top ? strata[0] : layer < strata.length ? strata[Math.max(0, layer)] : night);
                        }
                        paintBlock(context, x, floor + 4, 1, rows - floor, night);
                    }
                }
            }

            Repeater {
                id: colony
                model: Math.max(3, Math.round(antarctica.width / 90))
                delegate: PixelSprite {
                    required property int index
                    readonly property real walked: antarctica.travel * 2 + index * 44 + 30 * Math.floor(index / 3)
                    readonly property real middle: antarctica.asleep ? antarctica.width / 2 + (index - colony.count / 2) * 40 : antarctica.crossing(walked, 60) + 15
                    readonly property real slope: antarctica.slopeAt(middle)
                    readonly property bool sliding: slope > 24
                    pixelSize: 3
                    frames: sliding || antarctica.asleep ? penguinFrames.slice(0, 1) : penguinFrames
                    interval: 300
                    inks: ({ "#": "#1a212b", "w": "#f4f8fb", "e": antarctica.asleep ? "#1a212b" : "#ffffff", "o": "#ffb02e" })
                    x: antarctica.snap(middle - 15)
                    y: antarctica.snap(antarctica.surfaceAt(middle) - (sliding ? 24 : 33) + index % 2 * 3)
                    rotation: sliding ? 78 : 0
                }
            }
        }
    }

    Override {
        slot: "machines.popup"

        MachineStage {
            radius: 4

            MachineWorld {
                id: boot
                implicitWidth: 348
                implicitHeight: 456

                function verdict(reading) {
                    return asleep ? "DEPEND" : reading.warning ? " WARN " : "  OK  ";
                }

                function lamp(reading) {
                    return asleep ? "#ffd75e" : tone(reading, "#5fe06f");
                }

                PixelText {
                    x: 15
                    y: 12
                    color: Style.skin.sky
                    shade: Style.skin.skyShade
                    text: boot.machine.name
                }
                PixelText {
                    anchors.right: parent.right
                    anchors.rightMargin: 15
                    y: 12
                    color: Style.skin.sky
                    shade: Style.skin.skyShade
                    text: boot.asleep ? "kernel panic" : boot.machine.status
                }

                Column {
                    x: 15
                    y: 142
                    width: parent.width - 30
                    spacing: 5

                    Kernel {
                        message: "Linux version 7.2-arch1"
                    }
                    Entry {
                        state: boot.asleep ? "FAILED" : boot.verdict(boot.lead)
                        light: boot.asleep ? Style.alert : boot.lamp(boot.lead)
                        message: boot.asleep ? `No route to ${boot.machine.name}` : `Reached target ${boot.lead.label}`
                    }
                    Row {
                        x: 6
                        height: 48
                        spacing: 9
                        PixelText {
                            y: 6
                            pixelSize: 5
                            color: boot.tone(boot.lead, Style.accent)
                            text: boot.lead.headline.value
                        }
                        KitLabel {
                            y: 27
                            color: Style.neutral
                            text: `${boot.lead.headline.unit} ${boot.lead.caption}`
                        }
                    }
                    Repeater {
                        model: boot.others
                        delegate: Entry {
                            required property var modelData
                            state: boot.verdict(modelData)
                            light: boot.lamp(modelData)
                            message: `Started ${modelData.label.toLowerCase()}.service`
                            ratio: modelData.ratio
                            value: modelData.summary
                            ink: boot.tone(modelData, Style.neutral)
                        }
                    }
                    Repeater {
                        model: boot.disks
                        delegate: Entry {
                            required property var modelData
                            state: boot.verdict(modelData)
                            light: boot.lamp(modelData)
                            message: `Mounted ${modelData.label}`
                            ratio: modelData.ratio
                            value: modelData.summary
                            ink: boot.tone(modelData, Style.neutral)
                        }
                    }
                    Login {
                        host: boot.machine.name.toLowerCase()
                        beat: boot.beat
                    }
                }
            }
        }
    }

    Override {
        slot: "promethee.popup"

        Panorama {
            id: daemon
            readonly property PrometheeReport report: PrometheeReport {}
            implicitWidth: 340
            implicitHeight: journal.y + journal.implicitHeight + 14
            radius: 4
            vitals: Promethee.vitals
            module: "promethee"

            PixelText {
                x: 15
                y: 14
                color: Style.skin.sky
                shade: Style.skin.skyShade
                text: Style.skin.words.promethee
            }
            PixelText {
                anchors.right: parent.right
                anchors.rightMargin: 15
                y: 14
                color: Style.skin.skyDim
                shade: Style.skin.skyShade
                text: daemon.report.stateLabel
            }
            PixelText {
                x: 15
                y: 46
                pixelSize: 5
                color: Promethee.paused ? Style.skin.skyDim : Style.skin.sky
                shade: Style.skin.skyShade
                text: Promethee.available ? daemon.report.reading.headline.value : "FAILED"
            }
            KitLabel {
                x: 15
                y: 96
                width: parent.width - 30
                elide: Text.ElideRight
                font.weight: Font.Bold
                color: Style.skin.sky
                style: Text.Raised
                styleColor: Style.skin.skyShade
                text: Promethee.available ? daemon.report.reading.caption : daemon.report.notice
            }

            Column {
                id: journal
                x: 15
                y: Style.skin.clearing + 26
                width: parent.width - 30
                spacing: 5

                Kernel {
                    stamp: Promethee.elapsed
                    message: [daemon.report.since, daemon.report.context].filter(part => part).join(", ")
                }
                Entry {
                    visible: daemon.report.notice !== ""
                    state: "FAILED"
                    light: Style.alert
                    message: daemon.report.notice
                }
                Repeater {
                    model: Promethee.available ? daemon.report.facts : []
                    delegate: Entry {
                        required property var modelData
                        message: `${modelData.label}: ${modelData.value}`
                    }
                }
                Entry {
                    visible: Promethee.profile !== null
                    state: " LOAD "
                    light: "#ffd75e"
                    message: `${Style.skin.words.level}-${Promethee.level.level + 1}.target (~${Lang.tr("%1 min", Promethee.level.minutesLeft)})`
                    ratio: Promethee.level.ratio
                    value: `${Promethee.grouped(Promethee.level.into)} / ${Promethee.grouped(Promethee.level.span)}`
                    ink: Style.accent
                }
                Repeater {
                    model: daemon.report.topApps
                    delegate: Entry {
                        required property var modelData
                        readonly property bool live: modelData.app === Promethee.window?.app
                        state: live ? "ACTIVE" : "  OK  "
                        light: live ? Style.accent : "#5fe06f"
                        message: `Tracked ${modelData.app ?? ""}`
                        ratio: Promethee.trackedSeconds > 0 ? (modelData.seconds ?? 0) / Promethee.trackedSeconds : 0
                        value: Promethee.hoursMinutes(modelData.seconds ?? 0)
                        ink: live ? Style.accent : Style.neutral
                    }
                }
                Login {
                    host: "promethee"
                    beat: daemon.land?.beat ?? 0
                }
                Footer {
                    hint: daemon.report.hint
                    action: Promethee.available ? Lang.tr("Dashboard →") : ""
                }
            }
        }
    }

    Override {
        slot: "crypto.popup"

        Panorama {
            id: iceberg
            readonly property var holdings: Crypto.portfolio
            readonly property var headline: Crypto.splitPrice(Crypto.price)
            implicitWidth: 420
            implicitHeight: journal.y + journal.implicitHeight + 14
            radius: 4
            vitals: Crypto.vitals
            relief: Crypto.series.length > 1 ? Crypto.series : [Crypto.vitals.level]
            module: "crypto"

            PixelText {
                x: 15
                y: 14
                color: Style.skin.sky
                shade: Style.skin.skyShade
                text: Crypto.active?.name ?? Crypto.symbol
            }
            PixelText {
                anchors.right: parent.right
                anchors.rightMargin: 15
                y: 14
                color: Style.skin.skyDim
                shade: Style.skin.skyShade
                text: Crypto.stale ? "kernel panic" : Style.skin.words.crypto
            }
            Row {
                x: 15
                y: 42
                spacing: 9
                visible: !Crypto.loading
                PixelText {
                    pixelSize: 5
                    color: Crypto.stale ? Style.skin.skyDim : Style.skin.sky
                    shade: Style.skin.skyShade
                    text: iceberg.headline.value
                }
                PixelText {
                    y: 24
                    color: Style.skin.sky
                    shade: Style.skin.skyShade
                    text: iceberg.headline.unit
                }
            }
            PixelText {
                anchors.right: parent.right
                anchors.rightMargin: 15
                y: 50
                pixelSize: 3
                color: Style.trendColor(Crypto.trend)
                shade: Style.skin.skyShade
                text: Crypto.percent.replace("\u2212", "-")
            }

            Column {
                id: journal
                x: 15
                y: Style.skin.clearing + 26
                width: parent.width - 30
                spacing: 5

                Kernel {
                    message: Lang.tr("crypto: 1 h, 24 h, 7 d")
                }
                Repeater {
                    model: Crypto.alerts
                    delegate: Entry {
                        required property var modelData
                        state: " WARN "
                        light: Style.alert
                        message: modelData.title
                    }
                }
                Repeater {
                    model: Crypto.coins
                    delegate: Item {
                        id: unit
                        required property var modelData
                        readonly property color climate: Style.trendColor(modelData.trend)
                        width: parent.width
                        height: 18
                        Entry {
                            width: 150
                            state: unit.modelData.trend === "down" ? " DOWN " : "  UP  "
                            light: unit.climate
                            message: `${unit.modelData.symbol}${unit.modelData.active ? " *" : ""}`
                        }
                        CryptoSparkline {
                            x: 114
                            width: 54
                            height: 15
                            series: unit.modelData.series
                            stroke: unit.climate
                            stepped: true
                        }
                        Log {
                            anchors.right: changes.left
                            color: Style.text
                            text: unit.modelData.price
                        }
                        CryptoCells {
                            id: changes
                            anchors.right: parent.right
                            labels: [unit.modelData.change_1h, unit.modelData.change_24h, unit.modelData.change_7d]
                            tones: labels.map(label => Crypto.toneOf(label))
                        }
                    }
                }
                Entry {
                    visible: iceberg.holdings !== null
                    message: `Mounted ${Style.skin.words.portfolio}: ${iceberg.holdings?.total ?? ""} (${iceberg.holdings?.change_24h_pct ?? ""})`
                }
                Repeater {
                    model: iceberg.holdings?.positions ?? []
                    delegate: Entry {
                        required property var modelData
                        message: `${modelData.quantity} ${modelData.symbol}`
                        ratio: modelData.share ?? 0
                        value: modelData.value
                    }
                }
                Login {
                    host: "satoshi"
                    beat: iceberg.land?.beat ?? 0
                }
                Footer {
                    hint: Lang.tr("Wheel: next")
                    action: Lang.tr("Right click: chart →")
                }
            }
        }
    }

    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                const frame = penguinFrames[lit ? Math.floor(time / 5) % penguinFrames.length : 0];
                const waddle = lit ? Math.round(Math.sin(time * 0.3)) : 0;
                stamp(context, frame, 6 + waddle, 3, { "#": "#3d4f66", "w": "#ffffff", "o": "#ffa928", "e": lit ? "#ffffff" : "#3d4f66" });
                paintBlock(context, 3, 15, 17, 1, "#e6fbff");
                paintBlock(context, 4, 16, 15, 1, "#9fd8ea");
                paintBlock(context, 6, 17, 11, 1, "#5fa9c4");
                if (lit) {
                    for (let index = 0; index < 5; index++)
                        paintPixels(context, scatter(index + 3) * 22, Math.floor(wrap(time * 0.4 + index * 5, 15)), 1, "#ffffff");
                }
            }
        }
    }

    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                for (let y = 0; y < 17; y++) {
                    for (let x = 0; x < 19; x++) {
                        const corner = (x === 0 || x === 18) && (y === 0 || y === 16);
                        const edge = x === 0 || y === 0;
                        const shade = x === 18 || y === 16;
                        const gleam = wrap(x + y - time * 0.6, 70) < 3;
                        if (!corner)
                            paintPixels(context, 2 + x, 1 + y, 1, edge ? "#ffffff" : shade ? "#4f9fc0" : gleam ? "#ffffff" : x + y < 7 ? "#d4f6ff" : "#9fe0f2");
                    }
                }
                engrave(context, "#0f4a63");
            }
        }
    }

    Override {
        slot: "bar.world"

        BarWorld {
            readonly property int ice: lower.bottom - 8

            onSettled: context => {
                sprinkle(context, 56, 5, over(Style.text, 0.45), Style.text);
                for (const [seed, half, tall] of [[24, 9, 0.55], [6, 7, 0.36]]) {
                    const height = Math.round(lower.height * tall);
                    for (let line = 0; line < height; line++) {
                        const span = Math.round(half * Math.pow(line / height, 0.8) + (line % 7 > 4 ? 1 : 0));
                        paintPixels(context, seed - span, ice - height + line, span, "#cfeaf5");
                        paintPixels(context, seed, ice - height + line, span, "#7fb4cf");
                    }
                }
                paintBlock(context, 0, ice, columns, 4, "#eaf6fb");
                paintBlock(context, 0, ice + 4, columns, 10, "#2d6a86");
            }
            onDrawn: context => {
                for (let x = 0; x < columns; x++) {
                    const wave = upper.top + 4 + Math.round(5 * Math.sin(x * 0.16 + time * 0.045) + 3 * Math.sin(x * 0.31 - time * 0.03));
                    const curtain = Math.round((0.45 + 0.25 * Math.sin(x * 0.5 + time * 0.08)) * upper.height);
                    for (let line = 0; line < curtain; line += 2) {
                        const fade = 1 - line / curtain;
                        if (fade > dither(x, line >> 1) * 0.9)
                            paintBlock(context, x, wave + line, 1, 2, blend(ground, line < curtain * 0.35 ? "#5fe0c0" : line < curtain * 0.65 ? "#4fa8ff" : "#a06bff", 0.35 + fade * 0.55));
                    }
                }
                for (let bird = 0; bird < 2; bird++) {
                    const visit = patrol(10, 0.16 + bird * 0.09, bird * 47);
                    const penguin = penguinFrames[Math.floor(time / 4 + bird) % penguinFrames.length];
                    paintSprite(context, visit.back ? mirrored(penguin) : penguin, visit.x, ice + 1 + bird * 2 - penguin.length, { "#": "#1a212b", "w": "#f4f8fb", "e": "#ffffff", "o": "#ffb02e" }, "#6f86a0");
                }
                for (let index = 0; index < 26; index++) {
                    const flake = drop(index, 0.6);
                    paintPixels(context, Math.round(wrap(flake.x + 3 * Math.sin(time * 0.05 + index), columns)), flake.y, 1, "#ffffff");
                }
            }
        }
    }

    Override {
        slot: "overview.realm"

        Quest {
            seed: 26
            lakes: 1.0
            deep: "#0f4a6e"
            water: "#2a86ad"
            foam: "#ffffff"
            shore: "#b9e0ec"
            land: "#f2f9fc"
            grove: "#dff0f6"
            hill: "#ffffff"
            trail: "#a9cbdc"
            plank: "#2b5a78"
            flora: [{ art: Flora.rock, inks: { "h": "#ffffff", "g": "#bfe0ec", "G": "#86b9d0" } }, { art: Flora.vent, inks: { "y": "#ffffff", "r": "#eaf7fb", "h": "#ffffff", "g": "#cfe8f1", "G": "#93c3d8" } }, { art: Flora.rock, inks: { "h": "#ffffff", "g": "#d8edf4", "G": "#a3cbdc" } }]
            landmarks: [{ art: Flora.igloo, inks: { "h": "#ffffff", "g": "#b5d6e4", "G": "#8bb8cc", "k": "#1a3344" }, many: 5 }]
            hero: theme.penguinFrames
            heroInks: ({ "#": "#1a212b", "w": "#f4f8fb", "e": "#ffffff", "o": "#ffb02e" })
            heroColor: "#1a212b"
            heroShine: "#ffb02e"
        }
    }

    scene: PixelScene {
        property real walked: 20
        readonly property int ice: rows - 4

        function paintAurora(context) {
            for (let x = 0; x < columns; x++) {
                const crest = 4 + 3 * Math.sin(x * 0.07 + time * 0.03) + 2 * Math.sin(x * 0.19 - time * 0.05);
                const reach = asleep ? 3 : 4 + level * 14 + 3 * Math.sin(x * 0.5 + time * 0.08);
                for (let y = Math.max(0, Math.floor(crest)); y < Math.min(ice, crest + reach); y++) {
                    const strength = 1 - (y - crest) / reach;
                    const shade = Math.floor(strength * 3 + dither(x, y));
                    if (shade > 0)
                        paintPixels(context, x, y, 1, blend(Style.card, y - crest > reach * 0.55 && !asleep && !stormy ? "#9a6bff" : tint, shade * 0.2));
                }
            }
        }

        onAdvanced: walked += 0.2 + agitation * 1.8
        onDrawn: context => {
            paintStars(context, 20, 17, 16);
            paintAurora(context);
            paintBlock(context, 0, ice, columns, 4, faded("#a9cfe2"));
            paintBlock(context, 0, ice, columns, 1, faded("#eefaff"));
            for (let x = 0; x < columns; x += 9)
                paintBlock(context, x + Math.floor(scatter(x) * 5), ice + 2, 4, 1, faded("#7fb0c9"));
            for (let bird = 0; bird < 3; bird++) {
                const path = walked + bird * 14;
                const x = asleep ? 22 + bird * 16 : Math.floor(path % (columns + 46)) - 12;
                const waddle = asleep ? 0 : Math.floor(path / 2) % 2;
                const penguin = penguinFrames[waddle];
                paintSprite(context, penguin, x, ice + 1 - penguin.length + bird % 2, { "#": "#1a212b", "w": faded("#f4f8fb"), "e": asleep ? "#1a212b" : "#ffffff", "o": faded("#ffb02e") }, "#4b5b70");
            }
            if (asleep)
                paintSnore(context, 65, ice - 13);
        }
    }
}
