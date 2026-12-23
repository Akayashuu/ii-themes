import QtQuick
import qs.modules.common
import qs.modules.kit.clock
import qs.modules.kit.core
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

    component Frame: Rectangle {
        property bool hot: false
        radius: 8
        color: "transparent"
        border.width: 1
        border.color: hot ? Style.alert : Style.accent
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
                ClockPlugs {
                    width: parent.width
                    visible: implicitHeight > 0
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
