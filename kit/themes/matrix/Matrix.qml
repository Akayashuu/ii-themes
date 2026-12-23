import QtQuick
import qs.modules.common
import qs.modules.kit.core
import qs.modules.kit.crypto
import qs.modules.kit.machines
import qs.modules.kit.overview
import qs.modules.kit.promethee
import qs.services

Theme {
    id: theme
    card: "#060b07"
    accent: "#3ddc6a"
    text: "#d3f5da"
    focalHeight: 120

    readonly property string alphabet: "01<>[]{}#$%&*+=/;:?ABCDEF"
    readonly property var rabbitFrames: [
        [
            "......##.##...",
            "......##.##...",
            ".......####...",
            ".......##e##..",
            "...#########..",
            ".###########..",
            "##########....",
            ".#########....",
            "..##...##....."
        ],
        [
            ".....##.##....",
            "......####....",
            ".......####...",
            ".......##e##..",
            "..##########..",
            ".##########...",
            "##########....",
            "###.....###...",
            "#.........##.."
        ]
    ]

    skin: Skin {
        plate: "#d9050906"
        edge: Qt.alpha(Style.accent, 0.55)
        glow: Style.accent
        sky: "#eafff0"
        skyDim: "#8fc79d"
        skyShade: "#cc000000"
        words: ({
            music: Lang.tr("Signal"),
            day: Lang.tr("Cycle"),
            tasks: Lang.tr("Instructions"),
            promethee: Lang.tr("Wake up"),
            level: Lang.tr("Access"),
            apps: Lang.tr("Processes"),
            crypto: Lang.tr("Decoding"),
            coins: Lang.tr("Decoded streams"),
            portfolio: Lang.tr("Vault")
        })
    }

    component Console: Rectangle {
        default property alias content: screen.data
        property bool hot: false
        height: screen.implicitHeight + 26
        color: Style.skin.plate
        border.width: 1
        border.color: hot ? Style.alert : Style.skin.edge
        Column {
            id: screen
            x: 14
            y: 13
            width: parent.width - 28
            spacing: 7
        }
    }

    component Prompt: Row {
        property string host
        property string command
        KitLabel {
            color: Style.accent
            text: `root@${host}`
        }
        KitLabel {
            color: Style.muted
            text: ":~# "
        }
        KitLabel {
            text: command
        }
    }

    component Entry: Item {
        property string label
        property string value
        property real ratio
        property color ink: Style.accent
        property color valueInk: Style.neutral
        width: parent.width
        height: 17
        KitLabel {
            width: 86
            elide: Text.ElideMiddle
            text: label
        }
        KitLabel {
            x: 92
            font.pixelSize: 11
            color: ink
            text: "▮".repeat(Math.round(Math.min(1, ratio) * 8)).padEnd(8, "▯")
        }
        KitLabel {
            anchors.right: parent.right
            font.pixelSize: 11
            color: valueInk
            text: value
        }
    }

    component Fact: Item {
        property string label
        property string value
        property color ink: Style.text
        width: parent.width
        height: 17
        KitLabel {
            color: Style.neutral
            text: label
        }
        KitLabel {
            anchors.right: parent.right
            color: ink
            text: value
        }
    }

    Override {
        slot: "bar.clock"

        Item {
            implicitWidth: Style.vertical ? Appearance.sizes.verticalBarWidth : digits.implicitWidth
            implicitHeight: Style.vertical ? digits.implicitHeight : Appearance.sizes.barHeight

            Grid {
                id: digits
                anchors.centerIn: parent
                columns: Style.vertical ? 1 : 2
                spacing: Style.vertical ? 5 : 6

                Repeater {
                    model: DateTime.time.match(/\d+/g)
                    delegate: PixelSprite {
                        required property string modelData
                        required property int index
                        pixelSize: Style.dressed ? 5 : 3
                        frames: [PixelArt.compose(modelData.padStart(2, "0"))]
                        color: index === 0 ? Style.accent : Style.text
                    }
                }
            }
        }
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: construct
            readonly property int roof: vista ? height : module === "machines" ? 72 : Style.skin.clearing - (module === "crypto" ? 0 : 18)
            horizon: 152
            swing: 90

            PixelScene {
                id: rain
                readonly property int cellWidth: 9
                readonly property int cellHeight: 11
                readonly property int lanes: Math.ceil(width / cellWidth)
                readonly property int lines: Math.ceil(height / cellHeight)
                readonly property bool charted: construct.module === "crypto"
                readonly property int veiled: construct.module === "machines" ? 3 : 9
                readonly property var shades: [0.9, 0.7, 0.52, 0.38, 0.27, 0.18, 0.12].map(strength => blend(Style.card, tint, strength))
                anchors.fill: parent
                interval: 110
                vitals: construct.vitals

                function paintGlyph(context, lane, line, ink) {
                    const change = Math.floor((time + lane * 5 + line * 11) / 14);
                    context.fillStyle = ink;
                    context.fillText(theme.alphabet[Math.floor(scatter(lane * 31 + line * 7 + change) * theme.alphabet.length)], lane * cellWidth, line * cellHeight + 10);
                }

                function paintLane(context, lane, floor) {
                    const wealth = Math.max(0, Math.min(1, construct.levelAt(lane * cellWidth)));
                    if (scatter(lane + 5) > 0.6 + wealth * 0.4)
                        return;
                    const trail = 6 + Math.round(wealth * 12);
                    const loop = lines + trail + Math.floor(scatter(lane + 90) * 9);
                    const fallen = asleep ? 0 : construct.travel * (0.35 + scatter(lane + 40) * 0.5);
                    const head = Math.floor(wrap(fallen + scatter(lane) * loop, loop));
                    for (let step = 0; step < trail; step++) {
                        const line = head - step;
                        const shade = Math.floor(step / trail * shades.length);
                        if (line >= 0 && line < floor)
                            paintGlyph(context, lane, line, line < veiled ? shades[Math.min(shades.length - 1, shade + 4)] : step === 0 ? Style.text : shades[shade]);
                    }
                }

                function paintSkyline(context, lane, floor) {
                    for (let line = floor; line < lines; line++)
                        paintGlyph(context, lane, line, shades[Math.min(shades.length - 1, line - floor)]);
                    context.fillStyle = "#eafff0";
                    context.fillRect(lane * cellWidth, floor * cellHeight - 3, cellWidth, 3);
                }

                onDrawn: context => {
                    context.font = `11px "${Style.family}"`;
                    for (let lane = 0; lane < lanes; lane++) {
                        const floor = charted ? Math.round(construct.surfaceAt((lane + 0.5) * cellWidth) / cellHeight) : lines;
                        paintLane(context, lane, floor);
                        if (charted)
                            paintSkyline(context, lane, floor);
                    }
                }
            }

            PixelSprite {
                readonly property real run: construct.crossing(construct.travel * 5, 60)
                readonly property real leap: Math.abs(Math.sin(run / 26))
                pixelSize: 3
                color: construct.asleep ? Style.muted : "#f4fff7"
                inks: ({ "e": Style.card })
                interval: 200
                frames: construct.asleep ? rabbitFrames.slice(0, 1) : rabbitFrames
                x: construct.snap(construct.asleep ? construct.width / 2 - 21 : run)
                y: construct.snap((rain.charted ? construct.surfaceAt(x + 21) - 6 : construct.roof) - height - (construct.asleep ? 0 : leap * 12))
            }
        }
    }

    Override {
        slot: "machines.popup"

        MachineStage {
            radius: 6

            MachineWorld {
                id: core
                implicitWidth: 324
                implicitHeight: 450
                readonly property string host: machine.name.toLowerCase()

                PixelText {
                    x: 14
                    y: 12
                    color: Style.skin.sky
                    shade: Style.skin.skyShade
                    text: core.machine.name
                }
                PixelText {
                    anchors.right: parent.right
                    anchors.rightMargin: 14
                    y: 12
                    color: Style.skin.skyDim
                    shade: Style.skin.skyShade
                    text: core.asleep ? Lang.tr("signal lost") : core.machine.status
                }

                Console {
                    x: 9
                    y: 72
                    width: parent.width - 18
                    height: parent.height - 81
                    hot: core.stormy

                    Prompt {
                        host: core.host
                        command: core.asleep ? "ping" : "free -h"
                    }
                    Row {
                        spacing: 8

                        PixelText {
                            pixelSize: 6
                            text: core.asleep ? "NO SIG" : core.lead.headline.value
                            color: core.tone(core.lead, core.beat % 37 < 2 ? Style.accent : "#eafff0")
                            shade: Qt.alpha(Style.accent, 0.45)
                        }
                        KitLabel {
                            y: 28
                            color: Style.muted
                            text: core.lead.headline.unit
                        }
                    }
                    KitLabel {
                        color: Style.neutral
                        text: core.asleep ? Lang.tr("Host unreachable") : core.lead.caption
                    }
                    Repeater {
                        model: [core.lead, ...core.others]
                        delegate: Column {
                            id: gauge
                            required property var modelData
                            width: parent.width
                            spacing: 1

                            Fact {
                                label: gauge.modelData.label
                                value: gauge.modelData.summary
                                ink: core.tone(gauge.modelData, Style.text)
                            }
                            GaugeBar {
                                width: parent.width
                                ratio: gauge.modelData.ratio
                                fillColor: core.tone(gauge.modelData, Style.accent)
                            }
                        }
                    }
                    Prompt {
                        visible: core.disks.length > 0
                        host: core.host
                        command: "df -h"
                    }
                    Repeater {
                        model: core.disks
                        delegate: Entry {
                            required property var modelData
                            label: modelData.label
                            value: modelData.summary
                            ratio: modelData.ratio
                            ink: core.tone(modelData, Style.accent)
                            valueInk: core.tone(modelData, Style.neutral)
                        }
                    }
                    Prompt {
                        host: core.host
                        command: core.beat % 12 < 7 ? "█" : " "
                    }
                }
            }
        }
    }

    Override {
        slot: "promethee.popup"

        Panorama {
            id: awakening
            readonly property PrometheeReport report: PrometheeReport {}
            readonly property bool blinking: (land?.beat ?? 0) % 12 < 7
            implicitWidth: 340
            implicitHeight: shell.y + shell.height + 9
            radius: 6
            vitals: Promethee.vitals
            module: "promethee"

            PixelText {
                x: 14
                y: 14
                color: Style.accent
                shade: Style.skin.skyShade
                text: `${Style.skin.words.promethee}...`
            }
            PixelText {
                anchors.right: parent.right
                anchors.rightMargin: 14
                y: 14
                color: Style.skin.skyDim
                shade: Style.skin.skyShade
                text: awakening.report.stateLabel
            }
            PixelText {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 56
                pixelSize: 6
                color: Promethee.paused ? Style.skin.skyDim : Style.skin.sky
                shade: Style.skin.skyShade
                text: Promethee.available ? awakening.report.reading.headline.value : "NO SIG"
            }
            PixelText {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 118
                width: Math.min(implicitWidth, parent.width - 24)
                clip: true
                color: Style.accent
                shade: Style.skin.skyShade
                text: Promethee.available ? awakening.report.reading.caption : ""
            }

            Console {
                id: shell
                x: 9
                y: Style.skin.clearing - 18
                width: parent.width - 18
                hot: Promethee.vitals.stormy

                Prompt {
                    host: "promethee"
                    command: "uptime"
                }
                KitLabel {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    color: Style.neutral
                    text: awakening.report.notice || [awakening.report.since, awakening.report.context].filter(part => part).join(", ")
                }
                Repeater {
                    model: Promethee.available ? awakening.report.facts : []
                    delegate: Fact {
                        required property var modelData
                        label: modelData.label
                        value: modelData.value
                    }
                }
                Prompt {
                    visible: Promethee.profile !== null
                    host: "promethee"
                    command: Lang.tr("sudo level %1", Promethee.level.level + 1)
                }
                Column {
                    visible: Promethee.profile !== null
                    width: parent.width
                    spacing: 1
                    Fact {
                        label: `${Style.skin.words.level} ${Promethee.level.level} · ~${Lang.tr("%1 min", Promethee.level.minutesLeft)}`
                        value: `${Promethee.grouped(Promethee.level.into)} / ${Promethee.grouped(Promethee.level.span)}`
                    }
                    GaugeBar {
                        width: parent.width
                        ratio: Promethee.level.ratio
                        fillColor: Style.accent
                    }
                }
                Prompt {
                    visible: awakening.report.topApps.length > 0
                    host: "promethee"
                    command: "top"
                }
                Repeater {
                    model: awakening.report.topApps
                    delegate: Entry {
                        required property var modelData
                        label: modelData.app ?? ""
                        value: Promethee.hoursMinutes(modelData.seconds ?? 0)
                        ratio: Promethee.trackedSeconds > 0 ? (modelData.seconds ?? 0) / Promethee.trackedSeconds : 0
                        ink: modelData.app === Promethee.window?.app ? Style.text : Style.accent
                        valueInk: Style.text
                    }
                }
                Prompt {
                    host: "promethee"
                    command: awakening.blinking ? "█" : " "
                }
                Fact {
                    label: awakening.report.hint
                    value: Promethee.available ? Lang.tr("Dashboard →") : ""
                    ink: Style.accent
                }
            }
        }
    }

    Override {
        slot: "crypto.popup"

        Panorama {
            id: decoder
            readonly property var holdings: Crypto.portfolio
            readonly property var headline: Crypto.splitPrice(Crypto.price)
            implicitWidth: 420
            implicitHeight: shell.y + shell.height + 9
            radius: 6
            vitals: Crypto.vitals
            relief: Crypto.series.length > 1 ? Crypto.series : [Crypto.vitals.level]
            module: "crypto"

            PixelText {
                x: 14
                y: 14
                color: Style.accent
                shade: Style.skin.skyShade
                text: Crypto.active?.name ?? Crypto.symbol
            }
            PixelText {
                anchors.right: parent.right
                anchors.rightMargin: 14
                y: 14
                color: Style.skin.skyDim
                shade: Style.skin.skyShade
                text: Crypto.stale ? Lang.tr("signal lost") : Style.skin.words.crypto
            }
            Row {
                x: 14
                y: 44
                spacing: 9
                visible: !Crypto.loading
                PixelText {
                    pixelSize: 6
                    color: Crypto.stale ? Style.skin.skyDim : Style.skin.sky
                    shade: Style.skin.skyShade
                    text: decoder.headline.value
                }
                PixelText {
                    y: 30
                    color: Style.skin.sky
                    shade: Style.skin.skyShade
                    text: decoder.headline.unit
                }
            }
            PixelText {
                anchors.right: parent.right
                anchors.rightMargin: 14
                y: 56
                pixelSize: 3
                color: Style.trendColor(Crypto.trend)
                shade: Style.skin.skyShade
                text: Crypto.percent.replace("\u2212", "-")
            }

            Console {
                id: shell
                x: 9
                y: Style.skin.clearing
                width: parent.width - 18
                hot: Crypto.alerting

                Repeater {
                    model: Crypto.alerts
                    delegate: KitLabel {
                        required property var modelData
                        width: parent.width
                        elide: Text.ElideRight
                        color: Style.alert
                        text: `${modelData.kind === "below" ? "▼" : "▲"} ${modelData.title}`
                    }
                }
                Prompt {
                    visible: Crypto.coins.length > 0
                    host: "nebuchadnezzar"
                    command: Lang.tr("decode --1h --24h --7d")
                }
                Repeater {
                    model: Crypto.coins
                    delegate: Item {
                        id: stream
                        required property var modelData
                        width: parent.width
                        height: 19
                        KitLabel {
                            font.weight: stream.modelData.active ? Font.Bold : Font.Normal
                            color: stream.modelData.active ? "#eafff0" : Style.accent
                            text: `${stream.modelData.active ? ">" : " "} ${stream.modelData.symbol}`
                        }
                        CryptoSparkline {
                            x: 62
                            width: 78
                            height: 16
                            series: stream.modelData.series
                            stroke: Style.trendColor(stream.modelData.trend)
                            stepped: true
                        }
                        KitLabel {
                            anchors.right: changes.left
                            text: stream.modelData.price
                        }
                        CryptoCells {
                            id: changes
                            anchors.right: parent.right
                            y: 1
                            labels: [stream.modelData.change_1h, stream.modelData.change_24h, stream.modelData.change_7d]
                            tones: labels.map(label => Crypto.toneOf(label))
                        }
                    }
                }
                Prompt {
                    visible: decoder.holdings !== null
                    host: "nebuchadnezzar"
                    command: Lang.tr("cat vault  %1", decoder.holdings?.total ?? "")
                }
                Repeater {
                    model: decoder.holdings?.positions ?? []
                    delegate: Entry {
                        required property var modelData
                        label: modelData.symbol
                        value: `${modelData.quantity}  ${modelData.value}`
                        ratio: modelData.share ?? 0
                    }
                }
                Prompt {
                    host: "nebuchadnezzar"
                    command: (decoder.land?.beat ?? 0) % 12 < 7 ? "█" : " "
                }
                Fact {
                    label: Lang.tr("Wheel: next")
                    value: Lang.tr("Right click: chart →")
                    ink: Style.accent
                }
            }
        }
    }

    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                for (let y = 0; y < 9; y++) {
                    const inset = [2, 1, 0, 0, 0, 0, 0, 1, 2][y];
                    for (let x = inset; x < 20 - inset; x++) {
                        const red = x < 10;
                        const edge = y === 0 || y === 8 || x === inset || x === 19 - inset;
                        const glowing = red ? lit : false;
                        const body = red ? (glowing ? "#ff3b4a" : "#7a2a32") : over("#3ddc6a", lit ? 0.4 : 0.3);
                        paintPixels(context, 1 + x, 5 + y, 1, y === 2 && x > 2 && x < 17 ? blend(body, "#ffffff", 0.55) : edge ? blend(body, "#000000", 0.4) : body);
                    }
                }
                if (lit) {
                    for (let index = 0; index < 7; index++) {
                        const y = wrap(time * (0.4 + scatter(index) * 0.4) + index * 5, 24) - 3;
                        if (y < 4 || y > 14)
                            paintBlock(context, 2 + index * 3, y, 1, 2, "#3ddc6a");
                    }
                }
            }
        }
    }

    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                disc(context, 8, (distance, angle, x, y) => {
                    if (distance > 7.4)
                        return "#3ddc6a";
                    const fall = wrap(y - time * (0.3 + scatter(x + 20) * 0.5) + scatter(x + 40) * 17, 17) / 17;
                    return over("#3ddc6a", 0.06 + fall * fall * 0.4);
                });
                engrave(context, "#d8ffe2");
            }
        }
    }

    Override {
        slot: "bar.world"

        BarWorld {
            readonly property var alphabet: [["###", "..#", ".#."], ["#.#", ".##", "#.."], ["###", "#.#", "..#"], [".#.", "###", ".#."], ["##.", ".#.", "###"], ["#..", "##.", "#.#"], ["###", ".#.", "#.#"]]

            onDrawn: context => {
                const lines = Math.ceil(rows / 4);
                for (let lane = 0; lane < 8; lane++) {
                    for (let stream = 0; stream < 2; stream++) {
                        const tail = 10 + Math.floor(scatter(lane + stream * 40) * 14);
                        const head = Math.floor(wrap(drift * (0.25 + scatter(lane + stream * 9 + 3) * 0.5) + scatter(lane * 7 + stream * 31) * lines, lines + tail));
                        for (let step = 0; step < tail; step++) {
                            const line = head - step;
                            if (line < 0 || line >= lines)
                                continue;
                            const glyph = alphabet[Math.floor(scatter(lane * 17 + line * 3 + (step < 3 ? time : Math.floor(time / 23 + line))) * alphabet.length)];
                            const ink = step === 0 ? "#eafff0" : over(stormy && lane % 3 === 0 ? Style.alert : "#3ddc6a", 1 - step / tail * 0.9);
                            glyph.forEach((row, y) => {
                                for (let x = 0; x < 3; x++) {
                                    if (row[x] === "#")
                                        paintPixels(context, lane * 4 + x, line * 4 + y, 1, ink);
                                }
                            });
                        }
                    }
                }
                const visit = patrol(14, 0.55, 20);
                if (visit.lap % 3 === 0) {
                    const rabbit = rabbitFrames[Math.floor(time / 3) % rabbitFrames.length];
                    paintSprite(context, visit.back ? mirrored(rabbit) : rabbit, visit.x, lower.bottom - 10 - Math.round(5 * Math.abs(Math.sin(time * 0.25))), { "#": "#ffffff", "e": Style.card }, "#ffffff");
                }
            }
        }
    }

    Override {
        slot: "overview.realm"

        Circuit {
            board: "#07140b"
            copper: "#1f7a3d"
            resin: "#050805"
            pin: "#6f8f78"
            pulses: ["#3ddc6a", "#b8ffcb"]
            mascot: rabbitFrames
            mascotColor: "#ffffff"
            mascotInks: ({ "e": "#060b07" })
            silkscreen: "ZION MAINFRAME 1999"
        }
    }

    scene: PixelScene {
        property real fallen: 40
        readonly property int cellWidth: 9
        readonly property int cellHeight: 11
        readonly property int lanes: Math.floor(width / cellWidth)
        readonly property int lines: Math.floor(height / cellHeight)
        readonly property int trail: 4 + Math.round(level * 6)

        function glyphAt(lane, line) {
            const change = Math.floor((time + lane * 5 + line * 11) / 14);
            return theme.alphabet[Math.floor(scatter(lane * 31 + line * 7 + change) * theme.alphabet.length)];
        }

        function paintGlyph(context, lane, line, ink) {
            context.fillStyle = ink;
            context.fillText(glyphAt(lane, line), lane * cellWidth, line * cellHeight + 10);
        }

        function paintRain(context) {
            for (let lane = 0; lane < lanes; lane++) {
                if (scatter(lane + 5) > 0.6 + level * 0.4)
                    continue;
                const loop = lines + trail + Math.floor(scatter(lane + 90) * 3);
                const head = Math.floor((fallen * (0.5 + scatter(lane + 40)) + scatter(lane) * loop) % loop);
                for (let step = 0; step < trail; step++) {
                    const line = head - step;
                    if (line >= 0 && line < lines)
                        paintGlyph(context, lane, line, step === 0 ? Style.text : blend(Style.card, tint, 1 - step / trail));
                }
            }
        }

        function paintStatic(context) {
            const message = Lang.tr("NO SIGNAL");
            const start = Math.floor((lanes - message.length) / 2);
            const middle = Math.floor(lines / 2);
            for (let lane = 0; lane < lanes; lane++) {
                for (let line = 0; line < lines; line++) {
                    if (line !== middle && scatter(lane * 3 + line * 71 + Math.floor(time / 10)) < 0.3)
                        paintGlyph(context, lane, line, Style.track);
                }
            }
            if (time % 14 > 10)
                return;
            context.fillStyle = Style.text;
            [...message].forEach((letter, index) => context.fillText(letter, (start + index) * cellWidth, middle * cellHeight + 10));
        }

        onAdvanced: fallen += 0.18 + agitation * 1.1
        onDrawn: context => {
            context.font = `11px "${Style.family}"`;
            if (asleep)
                paintStatic(context);
            else
                paintRain(context);
        }
    }
}
