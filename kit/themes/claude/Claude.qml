import QtQuick
import qs.modules.common
import qs.modules.kit.clock
import qs.modules.kit.core
import qs.modules.kit.crypto
import qs.modules.kit.machines
import qs.modules.kit.music
import qs.modules.kit.overview
import qs.modules.kit.promethee

Theme {
    id: theme
    card: "#1f1e1b"
    accent: "#d97757"
    text: "#f0eee6"
    focalHeight: 190

    readonly property var critterFrames: [
        [
            "..##########..",
            "..##########..",
            "..##e####e##..",
            "####e####e####",
            "##############",
            "..##########..",
            "..##########..",
            "..#.#....#.#..",
            "..#.#....#.#.."
        ],
        [
            "..##########..",
            "..##########..",
            "..##e####e##..",
            "####e####e####",
            "##############",
            "..##########..",
            "..##########..",
            "...#.#..#.#...",
            "...#.#..#.#..."
        ],
        [
            "..##########..",
            "..##########..",
            "..##########..",
            "##############",
            "##############",
            "..##########..",
            "..##########..",
            "..#.#....#.#..",
            "..#.#....#.#.."
        ]
    ]

    Override {
        slot: "promethee.badge"

        Item {
            id: badge
            property bool pressed: false
            property int holdDuration: 550
            implicitWidth: Style.vertical ? Appearance.sizes.verticalBarWidth : critter.implicitWidth
            implicitHeight: critter.implicitHeight

            Grid {
                id: critter
                anchors.centerIn: parent
                columns: Style.vertical ? 1 : 2
                spacing: Style.vertical ? 3 : 7
                horizontalItemAlignment: Grid.AlignHCenter
                verticalItemAlignment: Grid.AlignVCenter
                scale: badge.pressed && Promethee.session ? 0.82 : 1

                Behavior on scale {
                    NumberAnimation {
                        duration: badge.pressed ? badge.holdDuration : 160
                        easing.type: Easing.OutCubic
                    }
                }

                PixelSprite {
                    color: Promethee.available ? Style.accent : Style.muted
                    frames: Promethee.running ? critterFrames.slice(0, 2) : critterFrames.slice(2)
                }
                KitLabel {
                    font.pixelSize: Style.dressed ? 15 : 12
                    font.weight: Style.dressed ? Font.Bold : Font.Normal
                    color: Style.dressed ? Style.skin.ink : Style.accent
                    text: Style.vertical ? Promethee.formatCompact(Promethee.session ? Promethee.elapsed : Promethee.todaySeconds) : Promethee.summary
                }
            }
        }
    }

    readonly property var spinner: ["·", "✢", "✳", "✶", "✻", "✽", "✻", "✶", "✳", "✢"]

    skin: Skin {
        plate: "#26241f"
        edge: "#4a463c"
        radius: 8
        words: ({
            promethee: "Promethee Code",
            level: Lang.tr("Level"),
            apps: Lang.tr("Processes"),
            crypto: "Crypto Code",
            coins: Lang.tr("Prices"),
            portfolio: Lang.tr("Portfolio")
        })
    }

    component Critter: PixelSprite {
        property bool resting: false
        color: resting ? Style.muted : "#d97757"
        inks: ({ "e": "#1f1e1b" })
    }

    component Welcome: Item {
        property string name
        property string figure
        property string remark
        property string status
        property bool resting: false
        property color ink: Style.accent
        property int figureSize: 27
        property real inset: 114
        property var poses: []
        property int stride: 420
        width: parent.width
        height: 100
        Critter {
            x: 16
            anchors.verticalCenter: parent.verticalCenter
            pixelSize: 5
            resting: parent.resting
            interval: stride
            frames: poses
        }
        Column {
            x: 102
            width: parent.width - inset
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            KitLabel {
                font.weight: Font.Bold
                text: name
            }
            KitLabel {
                width: parent.width
                elide: Text.ElideRight
                font.pixelSize: figureSize
                font.weight: Font.Bold
                color: resting ? Style.muted : ink
                text: figure
            }
            KitLabel {
                width: parent.width
                elide: Text.ElideRight
                font.pixelSize: 11
                color: Style.muted
                text: remark
            }
        }
        KitLabel {
            anchors.right: parent.right
            anchors.rightMargin: 12
            y: 9
            font.pixelSize: 11
            color: Style.muted
            text: status
        }
    }

    component Frame: Rectangle {
        property bool hot: false
        radius: 8
        color: "transparent"
        border.width: 1
        border.color: hot ? Style.alert : Style.accent
    }

    component Request: KitLabel {
        color: Style.neutral
    }

    component Call: Column {
        id: call
        property string tool
        property string argument
        property color light: Style.positive
        default property alias output: lines.data
        width: parent.width
        spacing: 3
        Row {
            spacing: 7
            KitLabel {
                color: call.light
                text: "●"
            }
            KitLabel {
                font.weight: Font.Bold
                text: call.tool
            }
            KitLabel {
                color: Style.neutral
                text: `(${call.argument})`
            }
        }
        Item {
            width: call.width
            height: lines.implicitHeight
            KitLabel {
                x: 15
                color: Style.muted
                text: "⎿"
            }
            Column {
                id: lines
                x: 32
                width: parent.width - 32
                spacing: 2
            }
        }
    }

    component Result: Item {
        property string label
        property string value
        property real ratio
        property color ink: Style.accent
        property color valueInk: Style.neutral
        width: parent?.width ?? 0
        height: 17
        KitLabel {
            width: 72
            elide: Text.ElideMiddle
            text: label
        }
        GaugeBar {
            x: 75
            y: 1
            width: Math.max(36, Math.min(90, parent.width - 83 - amount.implicitWidth))
            ratio: parent.ratio
            fillColor: ink
        }
        KitLabel {
            id: amount
            anchors.right: parent.right
            font.pixelSize: 11
            color: valueInk
            text: value
        }
    }

    component Thinking: Row {
        property int beat: 0
        property bool broken: false
        property string verb
        property string aside
        readonly property color ink: broken ? Style.alert : Style.accent
        spacing: 7
        KitLabel {
            width: 9
            color: ink
            text: broken ? "✗" : theme.spinner[Math.floor(beat / 2) % theme.spinner.length]
        }
        KitLabel {
            color: ink
            text: verb
        }
        KitLabel {
            color: Style.muted
            text: aside
        }
    }

    component Shortcuts: Item {
        property string hint
        property string action
        width: parent.width
        height: 15
        KitLabel {
            font.pixelSize: 11
            color: Style.muted
            text: hint
        }
        KitLabel {
            anchors.right: parent.right
            font.pixelSize: 11
            color: Style.accent
            text: action
        }
    }

    Override {
        slot: "kit.wallpaper"

        World {
            id: dunes
            horizon: height * 0.76
            swing: 48

            PixelScene {
                anchors.fill: parent
                still: true
                vitals: dunes.vitals
                cue: dunes.outline
                onDrawn: context => {
                    const dusk = ["#1f1e1b", "#2b2420", "#432e25", "#6b3f2e", "#a05a41", "#d97757", "#eda583"];
                    const base = Math.round(dunes.horizon / pixelSize);
                    for (let y = 0; y < rows; y++) {
                        for (let x = 0; x < columns; x += 2)
                            paintPixels(context, x, y, 2, dusk[Math.min(6, Math.floor(Math.pow(Math.min(1, y / base), 1.5) * 6 + dither(x >> 1, y)))]);
                    }
                    paintStars(context, Math.round(columns / 4), 9, base * 0.45);
                    const sun = Qt.point(Math.round(columns * 0.66), Math.round(base * 0.74));
                    for (let ray = 0; ray < 12; ray++) {
                        const angle = ray * Math.PI / 6 + 0.13;
                        const long = 34 + 7 * (ray % 3);
                        for (let step = 25; step < long; step++)
                            paintBlock(context, Math.round(sun.x + Math.cos(angle) * step) - 1, Math.round(sun.y + Math.sin(angle) * step) - 1, 3, 3, "#f3c4a8");
                    }
                    paintDisc(context, sun.x, sun.y, 21, "#f3c4a8");
                    paintDisc(context, sun.x, sun.y, 17, "#faece0");
                    [["#8a4a35", -16, 0.019, 0.4], ["#5f3427", -8, 0.026, 2.1], ["#3e2620", 1, 0.034, 4.4]].forEach(([ink, lift, pace, seed]) => {
                        for (let x = 0; x < columns; x++) {
                            const top = Math.round(base + lift - 6 * Math.sin(x * pace + seed) - 3 * Math.sin(x * pace * 2.3));
                            paintBlock(context, x, top, 1, rows - top, ink);
                            paintPixels(context, x, top, 1, blend(ink, "#f3c4a8", 0.35));
                        }
                    });
                    const soils = ["#2f2320", "#282020", "#221e1c", "#1f1e1b"];
                    for (let x = 0; x < columns; x++) {
                        const top = Math.round(dunes.surfaceAt(x * pixelSize) / pixelSize) + 12;
                        paintPixels(context, x, top, 1, "#d97757");
                        for (let y = top + 1; y < rows; y++)
                            paintPixels(context, x, y, 1, soils[Math.min(3, Math.floor((y - top) / 6 + dither(x, y)))]);
                        if (scatter(x + 7) < 0.1)
                            paintBlock(context, x, top - 2, 1, 2, "#8a4a35");
                    }
                }
            }

            PixelScene {
                anchors.fill: parent
                interval: 180
                vitals: dunes.vitals
                onDrawn: context => {
                    for (let index = 0; index < columns / 5; index++) {
                        const rise = wrap(scatter(index) * rows + time * (0.1 + agitation * 0.5) * (1 + index % 3), rows);
                        paintPixels(context, Math.floor(scatter(index + 20) * columns + 3 * Math.sin(rise * 0.09 + index)), Math.floor(rows - rise), 1, Qt.alpha("#ffd9bf", 0.7 * (1 - rise / rows)));
                    }
                }
            }

            Repeater {
                id: caravan
                model: Math.max(4, Math.round(dunes.width / 150))
                delegate: PixelSprite {
                    required property int index
                    readonly property real strolled: dunes.crossing(dunes.travel * 1.8 + index * (dunes.width + 90) / caravan.count + 23 * (index % 3), 90)
                    readonly property real hop: Math.max(0, Math.sin(dunes.beat * 0.35 + index * 2.4)) * (dunes.wrap(dunes.beat + index * 23, 70) < 9 ? 15 : 0)
                    pixelSize: 3 + index % 2
                    color: ["#d97757", "#e8926f", "#c96442"][index % 3]
                    interval: 260
                    inks: ({ "e": "#1f1e1b" })
                    frames: theme.critterFrames.slice(0, 2)
                    x: dunes.snap(strolled)
                    y: dunes.snap(dunes.surfaceAt(strolled + 24) + 39 - hop) - implicitHeight
                }
            }
        }
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: terminal
            readonly property bool popup: module !== "machines"
            readonly property bool perched: subject === "sidebar"
            readonly property int ledge: perched ? Style.skin.clearing : height - (popup ? 72 : 50)

            PixelScene {
                y: terminal.ledge - height + 30
                width: parent.width
                height: 111
                interval: 180
                vitals: terminal.vitals
                onDrawn: context => {
                    for (let index = 0; index < columns / 8; index++) {
                        const rise = wrap(scatter(index) * rows + time * (0.06 + agitation * 0.5) * (1 + index % 3), rows);
                        const height = rows - rise;
                        paintPixels(context, Math.floor(scatter(index + 20) * columns + 2 * Math.sin(rise * 0.12 + index)), Math.floor(height), 1, blend(Style.card, tint, 0.06 + 0.4 * height / rows));
                    }
                }
            }

            Frame {
                x: 16
                y: 16
                width: parent.width - 32
                height: 100
                visible: !terminal.perched
                color: Style.card
                hot: terminal.stormy
            }

            Repeater {
                id: parade
                model: Math.max(3, Math.round(terminal.width / 110))
                delegate: Critter {
                    required property int index
                    readonly property real strolled: terminal.crossing(terminal.travel * 2.2 + index * (terminal.width + 90) / parade.count + 13 * (index % 3), 90)
                    readonly property real hop: Math.max(0, Math.sin(terminal.beat * 0.35 + index * 2.4)) * (terminal.wrap(terminal.beat + index * 23, 70) < 9 ? 9 : 0)
                    x: terminal.snap(terminal.asleep ? 40 + index * 58 : strolled)
                    y: terminal.ledge - height - terminal.snap(terminal.asleep ? 0 : hop, 2)
                    pixelSize: (terminal.perched ? 3 : 2) + index % 2
                    resting: terminal.asleep
                    interval: 260
                    frames: resting ? critterFrames.slice(2) : critterFrames.slice(0, 2)
                }
            }

            Rectangle {
                x: 16
                y: terminal.ledge
                visible: !terminal.perched
                width: parent.width - 32
                height: 34
                radius: 8
                color: Style.card
                border.width: 1
                border.color: Style.skin.edge
                KitLabel {
                    x: 12
                    anchors.verticalCenter: parent.verticalCenter
                    text: terminal.beat % 12 < 7 ? "> █" : ">"
                }
            }
        }
    }

    Override {
        slot: "machines.popup"

        MachineStage {
            radius: 10

            MachineWorld {
                id: session
                implicitWidth: 340
                implicitHeight: 466
                readonly property var verbs: ["Cogitating", "Percolating", "Noodling", "Simmering", "Marinating", "Pondering"]

                component Report: Call {
                    id: report
                    property var readings
                    tool: "Bash"
                    Repeater {
                        model: report.readings
                        delegate: Result {
                            required property var modelData
                            label: modelData.label
                            value: modelData.summary
                            ratio: modelData.ratio
                            ink: modelData.warning ? Style.alert : Style.accent
                            valueInk: modelData.warning ? Style.alert : Style.neutral
                        }
                    }
                }

                Column {
                    anchors {
                        fill: parent
                        margins: 16
                    }
                    spacing: 13

                    Welcome {
                        name: session.machine.name
                        figure: session.amount(session.lead)
                        remark: session.asleep ? Lang.tr("session interrupted") : session.lead.caption
                        status: session.asleep ? "" : session.machine.status
                        resting: session.asleep
                        ink: session.tone(session.lead, Style.accent)
                        stride: 640 - 400 * session.vitals.agitation
                        poses: session.asleep ? critterFrames.slice(2) : critterFrames.slice(0, 2)
                    }
                    Request {
                        text: session.place === 0 ? Lang.tr("> how is the machine doing?") : Lang.tr("> and %1?", session.machine.name)
                    }
                    Report {
                        argument: "free -h"
                        light: session.asleep ? Style.alert : Style.positive
                        readings: [session.lead, ...session.others]
                    }
                    Report {
                        visible: session.disks.length > 0
                        argument: "df -h"
                        readings: session.disks
                    }
                    Thinking {
                        beat: session.beat
                        broken: session.asleep
                        verb: session.asleep ? Lang.tr("Connection error") : `${session.verbs[Math.floor(session.beat / 60 + session.place * 2) % session.verbs.length]}…`
                        aside: session.asleep ? "Retrying…" : `(${session.machine.cpu.summary} · esc to interrupt)`
                    }
                }
            }
        }
    }

    Override {
        slot: "promethee.popup"

        Panorama {
            id: focus
            readonly property PrometheeReport report: PrometheeReport {}
            readonly property bool resting: Promethee.vitals.asleep
            implicitWidth: 350
            implicitHeight: transcript.implicitHeight + 16 + 122
            radius: 10
            vitals: Promethee.vitals
            module: "promethee"

            Column {
                id: transcript
                x: 16
                y: 16
                width: parent.width - 32
                spacing: 12

                Welcome {
                    name: Style.skin.words.promethee
                    figure: Promethee.available ? focus.report.reading.headline.value : "--"
                    remark: Promethee.available ? focus.report.reading.caption : focus.report.notice
                    status: focus.report.stateLabel
                    resting: focus.resting
                    poses: focus.resting ? critterFrames.slice(2) : critterFrames.slice(0, 2)
                }
                Request {
                    text: Promethee.session ? Lang.tr("> how is my session going?") : Lang.tr("> how did the day go?")
                }
                Call {
                    visible: focus.report.notice !== ""
                    tool: "Error"
                    argument: "promethee"
                    light: Style.alert
                    KitLabel {
                        width: parent.width
                        wrapMode: Text.WordWrap
                        font.pixelSize: 12
                        color: Style.neutral
                        text: focus.report.notice
                    }
                }
                Call {
                    visible: Promethee.available
                    tool: "Focus"
                    argument: [focus.report.since, focus.report.context].filter(part => part).join(" · ")
                    light: Promethee.paused ? Style.muted : Style.positive
                    Repeater {
                        model: focus.report.facts
                        delegate: Item {
                            id: fact
                            required property var modelData
                            width: parent.width
                            height: 17
                            KitLabel {
                                text: fact.modelData.label
                            }
                            KitLabel {
                                anchors.right: parent.right
                                font.pixelSize: 12
                                color: Style.neutral
                                text: fact.modelData.value
                            }
                        }
                    }
                }
                Call {
                    visible: Promethee.profile !== null
                    tool: "Read"
                    argument: Lang.tr("level-%1.md", Promethee.level.level)
                    Result {
                        label: Lang.tr("~%1 min", Promethee.level.minutesLeft)
                        ratio: Promethee.level.ratio
                        value: Promethee.progress
                    }
                }
                Call {
                    visible: focus.report.topApps.length > 0
                    tool: "Bash"
                    argument: "ps --sort=-time"
                    Repeater {
                        model: focus.report.topApps
                        delegate: Result {
                            required property var modelData
                            label: modelData.app ?? ""
                            value: Promethee.hoursMinutes(modelData.seconds ?? 0)
                            ratio: Promethee.trackedSeconds > 0 ? (modelData.seconds ?? 0) / Promethee.trackedSeconds : 0
                            ink: modelData.app === Promethee.window?.app ? Style.accent : Style.muted
                        }
                    }
                }
                Thinking {
                    beat: focus.land?.beat ?? 0
                    broken: !Promethee.available
                    verb: !Promethee.available ? Lang.tr("Connection error") : Promethee.paused ? Lang.tr("Paused…") : Promethee.session ? "Focusing…" : Lang.tr("Ready")
                    aside: Promethee.available ? `(${Promethee.hoursMinutes(Promethee.trackedSeconds)} · esc to interrupt)` : ""
                }
            }
            Shortcuts {
                x: 18
                y: parent.height - 28
                width: parent.width - 36
                hint: focus.report.hint
                action: Promethee.available ? Lang.tr("Dashboard →") : ""
            }
        }
    }

    Override {
        slot: "clock.popup"

        Panorama {
            id: agenda
            implicitWidth: 350
            implicitHeight: transcript.implicitHeight + 16 + 122
            radius: 10
            vitals: Clock.vitals
            module: "clock"

            Column {
                id: transcript
                x: 16
                y: 16
                width: parent.width - 32
                spacing: 12

                Welcome {
                    name: `${Clock.weekday} ${Clock.dayMonth}`
                    figure: Clock.time
                    remark: Lang.tr("day %1, week %2", Clock.dayOfYear, Clock.week)
                    status: `:${Clock.seconds}`
                    poses: critterFrames.slice(0, 2)
                }
                Request {
                    text: Lang.tr("> what day is it?")
                }
                Call {
                    tool: "Bash"
                    argument: "cal"
                    ClockCalendar {
                        width: parent.width
                        curve: 4
                        rowHeight: 17
                    }
                }
                Call {
                    tool: "Update Todos"
                    argument: `${Clock.tasks.length}`
                    light: Clock.tasks.length > 0 ? Style.accent : Style.positive
                    Repeater {
                        model: Clock.tasks.length > 0 ? Clock.tasks.slice(0, 5).map(task => `☐ ${task}`) : [Lang.tr("☒ Nothing pending")]
                        delegate: KitLabel {
                            required property string modelData
                            width: parent?.width ?? 0
                            elide: Text.ElideRight
                            color: Style.neutral
                            text: modelData
                        }
                    }
                }
                Call {
                    tool: "Bash"
                    argument: "uptime"
                    Result {
                        label: Lang.tr("Day")
                        ratio: Clock.dayRatio
                        value: Lang.tr("up %1", Clock.uptimeLabel)
                    }
                }
                Thinking {
                    beat: agenda.land?.beat ?? 0
                    verb: "Ticking…"
                    aside: "(esc to interrupt)"
                }
            }
            Shortcuts {
                x: 18
                y: parent.height - 28
                width: parent.width - 36
                hint: Lang.tr("? for shortcuts")
                action: Lang.tr("Moon: %1", Clock.moon.toLowerCase())
            }
        }
    }

    Override {
        slot: "music.popup"

        Panorama {
            id: concert
            readonly property string blocks: " ▁▂▃▄▅▆▇█"
            implicitWidth: 420
            implicitHeight: transcript.implicitHeight + 16 + 122
            radius: 10
            vitals: Music.vitals
            module: "music"

            Column {
                id: transcript
                x: 16
                y: 16
                width: parent.width - 32
                spacing: 12

                Item {
                    width: parent.width
                    height: 100
                    Welcome {
                        name: Music.stateLabel
                        figure: Music.available ? Music.title : Lang.tr("Nothing playing")
                        figureSize: 19
                        remark: Music.artist
                        inset: 196
                        resting: !Music.playing
                        stride: 260
                        poses: Music.playing ? critterFrames.slice(0, 2) : critterFrames.slice(2)
                    }
                    MusicCover {
                        anchors.right: parent.right
                        anchors.rightMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        width: 68
                        height: 68
                        radius: 6
                    }
                }
                Request {
                    text: Music.available ? Lang.tr("> what is this sound?") : Lang.tr("> play some music")
                }
                Call {
                    visible: Music.available
                    tool: "Play"
                    argument: Music.source
                    light: Music.playing ? Style.positive : Style.muted
                    Result {
                        visible: Music.timed
                        label: Music.elapsed
                        ratio: Music.ratio
                        value: Lang.tr("%1 left", Music.remaining)
                    }
                    KitLabel {
                        visible: Music.album !== ""
                        width: parent.width
                        elide: Text.ElideRight
                        color: Style.neutral
                        text: Lang.tr("Album: %1", Music.album)
                    }
                }
                Call {
                    visible: Music.available
                    tool: "Listen"
                    argument: "cava"
                    light: Music.playing ? Style.positive : Style.muted
                    KitLabel {
                        font.pixelSize: 12
                        lineHeight: 13
                        lineHeightMode: Text.FixedHeight
                        color: Music.playing ? Style.accent : Style.muted
                        text: [8, 0].map(floor => Music.relief.map(level => concert.blocks[Math.max(0, Math.min(8, Math.round(level * 16) - floor))].repeat(2)).join("")).join("\n")
                    }
                }
                Thinking {
                    beat: concert.land?.beat ?? 0
                    verb: Music.playing ? "Grooving…" : Music.available ? Lang.tr("Paused…") : Lang.tr("Ready")
                    aside: Music.timed ? `(${Music.elapsed} / ${Music.total} · esc to interrupt)` : ""
                }
            }
            Shortcuts {
                x: 18
                y: parent.height - 28
                width: parent.width - 36
                hint: Music.hint
                action: Lang.tr("Next →")
            }
        }
    }

    Override {
        slot: "crypto.popup"

        Panorama {
            id: market
            readonly property var holdings: Crypto.portfolio
            implicitWidth: 420
            implicitHeight: transcript.implicitHeight + 16 + 122
            radius: 10
            vitals: Crypto.vitals
            module: "crypto"

            Column {
                id: transcript
                x: 16
                y: 16
                width: parent.width - 32
                spacing: 12

                Welcome {
                    name: Crypto.active?.name ?? Crypto.symbol
                    figure: Crypto.loading ? "…" : Crypto.price
                    remark: Crypto.stale ? Lang.tr("Offline") : Style.skin.words.crypto
                    resting: Crypto.stale
                    poses: Crypto.stale ? critterFrames.slice(2) : critterFrames.slice(0, 2)
                    KitLabel {
                        anchors.right: parent.right
                        anchors.rightMargin: 14
                        y: 39
                        font.pixelSize: 17
                        font.weight: Font.Bold
                        color: Style.trendColor(Crypto.trend)
                        text: Crypto.percent
                    }
                }
                Request {
                    text: Lang.tr("> do I sell or do I hold?")
                }
                Repeater {
                    model: Crypto.alerts
                    delegate: Call {
                        id: warning
                        required property var modelData
                        tool: "Alert"
                        argument: modelData.kind === "below" ? "▼" : "▲"
                        light: Style.alert
                        KitLabel {
                            width: parent.width
                            elide: Text.ElideRight
                            color: Style.alert
                            text: warning.modelData.title
                        }
                    }
                }
                Call {
                    visible: Crypto.series.length > 1
                    tool: "Plot"
                    argument: `${Crypto.symbol}, "${Lang.tr("24 h")}"`
                    light: Style.trendColor(Crypto.trend)
                    CryptoSparkline {
                        width: parent.width
                        height: 60
                        series: Crypto.series
                        stroke: Style.trendColor(Crypto.trend)
                        stepped: true
                    }
                }
                Call {
                    visible: Crypto.coins.length > 0
                    tool: "WebFetch"
                    argument: Crypto.periods.join(", ")
                    Repeater {
                        model: Crypto.coins
                        delegate: Item {
                            id: quote
                            required property var modelData
                            width: parent.width
                            height: 19
                            CryptoCoinIcon {
                                coin: quote.modelData
                                size: 16
                            }
                            KitLabel {
                                x: 24
                                font.weight: quote.modelData.active ? Font.Bold : Font.Normal
                                color: quote.modelData.active ? Style.accent : Style.text
                                text: quote.modelData.symbol
                            }
                            KitLabel {
                                anchors.right: changes.left
                                text: quote.modelData.price
                            }
                            CryptoCells {
                                id: changes
                                anchors.right: parent.right
                                y: 1
                                labels: [quote.modelData.change_1h, quote.modelData.change_24h, quote.modelData.change_7d]
                                tones: labels.map(label => Crypto.toneOf(label))
                            }
                        }
                    }
                }
                Call {
                    visible: market.holdings !== null
                    tool: "Read"
                    argument: Lang.tr("portfolio.json · %1", market.holdings?.total ?? "")
                    Repeater {
                        model: market.holdings?.positions ?? []
                        delegate: Result {
                            required property var modelData
                            label: modelData.symbol
                            value: `${modelData.quantity}  ${modelData.value}`
                            ratio: modelData.share ?? 0
                            ink: modelData.color
                        }
                    }
                }
                Thinking {
                    beat: market.land?.beat ?? 0
                    broken: Crypto.stale
                    verb: Crypto.stale ? Lang.tr("Connection error") : "Hodling…"
                    aside: Crypto.stale ? "Retrying…" : Lang.tr("(this is not advice)")
                }
            }
            Shortcuts {
                x: 18
                y: parent.height - 28
                width: parent.width - 36
                hint: Lang.tr("Wheel: next")
                action: Lang.tr("Right click: chart →")
            }
        }
    }

    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                const breath = time % 20 < 10 ? 0 : 1;
                paintBlock(context, centre - 1, middle - 8 - breath, 3, 17 + breath * 2, "#d97757");
                paintBlock(context, centre - 8 - breath, middle - 1, 17 + breath * 2, 3, "#d97757");
                for (const [across, down] of [[-1, -1], [1, -1], [-1, 1], [1, 1]]) {
                    for (let step = 4; step <= 6; step++)
                        paintBlock(context, centre + across * step - 1, middle + down * step - 1, 3, 3, "#d97757");
                }
                disc(context, 6, () => "#d97757");
                engrave(context, "#fff5ea");
            }
        }
    }

    Override {
        slot: "bar.world"

        BarWorld {
            readonly property var shell: ({ "#": "#d97757", "e": "#1f1e1b" })

            onDrawn: context => {
                const petals = 8;
                const pulse = 8 + 4 * Math.sin(time * 0.09);
                for (let petal = 0; petal < petals; petal++) {
                    const angle = petal * Math.PI * 2 / petals + time * 0.015;
                    const reach = Math.round(pulse + (petal % 2 ? 2 : -1));
                    for (let step = 2; step <= reach; step++)
                        paintBlock(context, centre + Math.cos(angle) * step, upper.middle + Math.sin(angle) * step, step < reach - 2 ? 2 : 1, step < reach - 2 ? 2 : 1, "#d97757");
                }
                paintBlock(context, centre - 2, upper.middle - 2, 5, 5, "#e89a7e");
                for (let index = 0; index < 12; index++) {
                    const thought = drop(index, 0.5);
                    paintBlock(context, thought.x, rows - thought.y, 1, 1, over("#d97757", 0.75));
                }
                const crowd = Math.max(1, Math.min(3, Math.floor(lower.height / 24)));
                for (let index = 0; index < crowd; index++) {
                    const visit = patrol(14, 0.22 + index * 0.08, index * 31);
                    const critter = critterFrames[Math.floor(time / 3 + index) % critterFrames.length];
                    const floor = lower.bottom - 2 - index * 22;
                    const hop = Math.round(6 * Math.max(0, Math.sin(time * 0.16 + index * 2)));
                    for (let x = 0; x < columns; x += 2)
                        paintPixels(context, x, floor, 1, over("#d97757", 0.5));
                    paintSprite(context, critter, visit.x, floor - critter.length - hop, shell, "#e89a7e");
                }
            }
        }
    }

    Override {
        slot: "overview.realm"

        Quest {
            seed: 14
            lakes: 0.95
            deep: "#b9ad94"
            water: "#cfc4ab"
            foam: "#faf7ee"
            shore: "#e3d8bf"
            land: "#f0eadb"
            grove: "#e6dcc6"
            hill: "#f7f2e6"
            trail: "#ecc3a6"
            plank: "#5b4a3c"
            podium: "#6b4f3f"
            flora: [{ art: Flora.spark, inks: { "#": "#d97757" } }, { art: Flora.spark, inks: { "#": "#d9b08f" } }, { art: Flora.bush, inks: { "h": "#c5cfa8", "g": "#9fae80", "G": "#7d8d62", "t": "#5a3a22" } }, { art: Flora.bloom, inks: { "g": "#d97757", "y": "#fff3d6", "s": "#7d8d62" } }]
            landmarks: [{ art: Flora.tree, inks: { "h": "#e9a283", "g": "#d97757", "G": "#b3583b", "t": "#5b4a3c" }, many: 14 }]
            hero: theme.critterFrames.slice(0, 2)
            heroInks: ({ "e": "#1f1e1b" })
            heroColor: "#d97757"
            heroShine: "#ef9a7c"
        }
    }

    scene: PixelScene {
        property real walked: 12
        property real turned: 0
        readonly property int floor: rows - 3

        function paintSpark(context) {
            const centreX = 70;
            const centreY = 11;
            for (let ray = 0; ray < 11; ray++) {
                const angle = turned + ray * Math.PI * 2 / 11;
                const pulse = 1 + 0.18 * Math.sin(time * 0.25 + ray * 2.1);
                const reach = asleep ? 3 : (4 + level * 7) * pulse;
                for (let distance = 0; distance < reach; distance += 0.5)
                    paintBlock(context, centreX + Math.cos(angle) * distance, centreY + Math.sin(angle) * distance, distance < reach * 0.6 ? 2 : 1, 1, tint);
            }
        }

        function paintThoughts(context) {
            for (let index = 0; index < 14; index++) {
                const rise = wrap(scatter(index) * floor + time * (0.05 + agitation * 0.3), floor);
                const ink = blend(Style.card, tint, 0.2 + 0.4 * scatter(index + 9));
                paintPixels(context, Math.floor(scatter(index + 20) * columns), Math.floor(floor - rise), 1 + index % 3, ink);
            }
        }

        function paintCritter(context) {
            const lane = 42;
            const x = asleep ? 18 : 3 + Math.floor(bounce(walked, lane));
            const critter = critterFrames[asleep ? 2 : Math.floor(walked / 2) % 2];
            const hop = awake && time % 60 < 8 ? Math.round(Math.sin(time % 60 / 8 * Math.PI) * 4) : 0;
            paintSprite(context, critter, x, floor - critter.length - hop, { "#": faded("#d97757"), "e": "#1f1e1b" }, faded("#e89a7e"));
            if (asleep)
                paintSnore(context, x + 16, floor - 9);
        }

        onAdvanced: {
            walked += 0.25 + agitation * 1.6;
            turned += asleep ? 0 : 0.02 + agitation * 0.2;
        }
        onDrawn: context => {
            paintThoughts(context);
            paintSpark(context);
            paintBlock(context, 0, floor, columns, 1, Style.muted);
            paintCritter(context);
        }
    }
}
