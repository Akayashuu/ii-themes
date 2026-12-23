import QtQuick
import qs.modules.kit.clock
import qs.modules.kit.core
import qs.modules.kit.crypto
import qs.modules.kit.machines
import qs.modules.kit.music
import qs.modules.kit.overview
import qs.modules.kit.promethee

Theme {
    id: theme
    card: "#212121"
    accent: "#19c37d"
    text: "#ececec"
    definition: 1440
    pixelated: false

    skin: Skin {
        plate: "#2a2a2a"
        edge: "#3a3a3a"
        radius: 16
        words: ({
            promethee: "Promethee",
            level: Lang.tr("Level"),
            apps: Lang.tr("Your apps"),
            crypto: "Crypto",
            coins: Lang.tr("Your cryptos"),
            portfolio: Lang.tr("Portfolio")
        })
    }

    component Blossom: Canvas {
        width: 18
        height: 18
        onPaint: {
            const context = getContext("2d");
            context.reset();
            context.strokeStyle = "#ffffff";
            context.lineWidth = 1.5;
            context.translate(width / 2, height / 2);
            for (let petal = 0; petal < 6; petal++) {
                context.rotate(Math.PI / 3);
                context.beginPath();
                context.ellipse(-2.6, -8, 5.2, 9);
                context.stroke();
            }
        }
    }

    component Avatar: Rectangle {
        property bool idle: false
        property real turn: 0
        width: 26
        height: 26
        radius: 13
        color: idle ? Style.muted : "#19c37d"
        Blossom {
            anchors.centerIn: parent
            rotation: parent.turn
        }
    }

    component Banner: Item {
        property string name
        property string model
        property string status
        width: parent.width
        height: 20
        Row {
            spacing: 6
            KitLabel {
                font.pixelSize: 16
                font.weight: Font.DemiBold
                text: name
            }
            KitLabel {
                font.pixelSize: 16
                color: Style.muted
                text: model
            }
        }
        KitLabel {
            anchors.right: parent.right
            y: 3
            color: Style.muted
            text: status
        }
    }

    component Question: Rectangle {
        property alias text: words.text
        anchors.right: parent.right
        width: words.implicitWidth + 28
        height: 34
        radius: 17
        color: "#303030"
        KitLabel {
            id: words
            anchors.centerIn: parent
        }
    }

    component Answer: Item {
        default property alias content: sentences.data
        property alias turn: portrait.turn
        property alias idle: portrait.idle
        width: parent.width
        height: Math.max(portrait.height, sentences.implicitHeight)
        Avatar {
            id: portrait
        }
        Column {
            id: sentences
            x: 36
            width: parent.width - 36
            spacing: 8
        }
    }

    component Statement: Column {
        property alias text: figure.text
        property alias remark: footnote.text
        property color ink: Style.text
        width: parent.width
        spacing: 3
        KitLabel {
            id: figure
            font.pixelSize: 34
            font.weight: Font.DemiBold
            color: ink
        }
        KitLabel {
            id: footnote
            width: parent.width
            elide: Text.ElideRight
            color: Style.neutral
        }
    }

    component Bullet: Column {
        property string label
        property string value
        property real ratio
        property color ink: Style.accent
        property color valueInk: Style.neutral
        width: parent.width
        spacing: 5
        Item {
            width: parent.width
            height: 17
            KitLabel {
                width: parent.width - amount.implicitWidth - 8
                elide: Text.ElideRight
                font.weight: Font.DemiBold
                text: `•  ${label}`
            }
            KitLabel {
                id: amount
                anchors.right: parent.right
                color: valueInk
                text: value
            }
        }
        GaugeBar {
            width: parent.width
            ratio: parent.ratio
            fillColor: ink
        }
    }

    component Composer: Rectangle {
        property string hint
        property string action
        property bool idle: false
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            margins: 14
        }
        height: 44
        radius: 22
        color: "#303030"
        border.width: 1
        border.color: "#3f3f3f"
        KitLabel {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            color: Style.neutral
            text: hint
        }
        KitLabel {
            anchors.right: send.left
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            color: Style.text
            text: action
        }
        Rectangle {
            id: send
            anchors {
                right: parent.right
                rightMargin: 7
                verticalCenter: parent.verticalCenter
            }
            width: 30
            height: 30
            radius: 15
            color: idle ? Style.muted : "#ffffff"
            KitLabel {
                anchors.centerIn: parent
                font.pixelSize: 16
                font.weight: Font.Bold
                color: "#0d0d0d"
                text: "↑"
            }
        }
    }

    Override {
        slot: "kit.wallpaper"

        World {
            id: voice
            readonly property real breath: 1 + (0.02 + vitals.agitation * 0.05) * Math.sin(beat * 0.14)

            Repeater {
                model: 4
                delegate: Rectangle {
                    required property int index
                    anchors.centerIn: orb
                    width: orb.width + 70 + index * 110 + 14 * Math.sin(voice.beat * 0.09 - index)
                    height: width
                    radius: width / 2
                    color: Qt.alpha(voice.tint, 0.05 - index * 0.011)
                }
            }

            Canvas {
                id: orb
                readonly property int beat: voice.beat
                x: (parent.width - width) / 2
                y: parent.height * 0.44 - height / 2
                width: Math.round(parent.height * 0.4)
                height: width
                scale: voice.breath
                onBeatChanged: requestPaint()
                onWidthChanged: requestPaint()
                onPaint: {
                    const context = getContext("2d");
                    context.reset();
                    context.beginPath();
                    context.arc(width / 2, width / 2, width / 2 - 1, 0, Math.PI * 2);
                    context.clip();
                    const sheen = context.createLinearGradient(0, 0, 0, height);
                    sheen.addColorStop(0, "#f4fffa");
                    sheen.addColorStop(0.5, Qt.lighter(voice.tint, 1.5));
                    sheen.addColorStop(1, voice.tint);
                    context.fillStyle = sheen;
                    context.fillRect(0, 0, width, height);
                    const stir = width * (0.05 + voice.vitals.agitation * 0.06);
                    for (let layer = 0; layer < 4; layer++) {
                        const wash = context.createLinearGradient(0, 0, 0, height);
                        wash.addColorStop(0.2, Qt.alpha(layer % 2 ? "#ffffff" : voice.tint, 0.55));
                        wash.addColorStop(1, Qt.alpha(voice.tint, 0.1));
                        context.fillStyle = wash;
                        context.beginPath();
                        context.moveTo(0, height);
                        for (let x = 0; x <= width + 4; x += 4)
                            context.lineTo(x, height * (0.4 + layer * 0.13) + stir * Math.sin(x / width * (4 + layer) + voice.travel * (0.09 + layer * 0.03) + layer * 2) + stir * 0.6 * Math.sin(x / width * 9 - voice.travel * 0.07 + layer));
                        context.lineTo(width, height);
                        context.fill();
                    }
                }
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height * 0.82
                spacing: 12

                Repeater {
                    model: 9
                    delegate: Rectangle {
                        required property int index
                        readonly property real swell: Math.abs(Math.sin(voice.beat * 0.16 + index * 0.9)) * (1 - Math.abs(index - 4) / 6)
                        anchors.verticalCenter: parent?.verticalCenter
                        width: 8
                        height: 10 + swell * (26 + voice.vitals.agitation * 50)
                        radius: 4
                        color: Qt.alpha(Style.text, 0.75)
                    }
                }
            }
        }
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: chat
            readonly property bool perched: subject === "sidebar"
            readonly property int floor: perched ? Style.skin.clearing + 14 : height
            horizon: floor - 78
            swing: module === "crypto" ? 36 : 50

            Canvas {
                readonly property int beat: chat.beat
                y: chat.floor - height
                width: parent.width
                height: 136
                onBeatChanged: {
                    if (beat % 2)
                        requestPaint();
                }
                onWidthChanged: requestPaint()
                onPaint: {
                    const context = getContext("2d");
                    context.reset();
                    const top = chat.floor - height;
                    const stir = chat.asleep ? 1 : 4 + chat.vitals.agitation * 9;
                    for (let layer = 0; layer < 3; layer++) {
                        const glow = context.createLinearGradient(0, 0, 0, height);
                        glow.addColorStop(0, Qt.alpha(chat.tint, 0.3));
                        glow.addColorStop(1, Qt.alpha(chat.tint, 0.02));
                        context.fillStyle = glow;
                        context.beginPath();
                        context.moveTo(0, height);
                        for (let x = 0; x <= width + 6; x += 6) {
                            const ripple = Math.sin(x * (0.011 + layer * 0.004) + chat.travel * (0.05 + layer * 0.02) + layer * 2);
                            context.lineTo(x, chat.surfaceAt(x) - top + layer * 9 + ripple * stir);
                        }
                        context.lineTo(width, height);
                        context.fill();
                    }
                }
            }

            Avatar {
                readonly property real rolled: chat.asleep ? chat.width / 2 : chat.crossing(chat.travel * 3.2, width)
                x: rolled
                y: chat.floor - (chat.perched ? 14 : 58) - height
                idle: chat.asleep
                turn: rolled / 13 * 180 / Math.PI
            }

            Composer {
                visible: chat.module === "machines"
                hint: Lang.tr("Ask the machines")
                idle: chat.asleep
            }
        }
    }

    Override {
        slot: "machines.popup"

        MachineStage {
            radius: 20

            MachineWorld {
                id: speaker
                implicitWidth: 330
                implicitHeight: 492
                readonly property var questions: place === 0
                    ? [Lang.tr("Do you have any memory left?"), Lang.tr("And the rest?")]
                    : [Lang.tr("What about you, %1?", machine.name), Lang.tr("Go on, give me details")]

                Column {
                    anchors {
                        fill: parent
                        margins: 16
                    }
                    spacing: 13

                    Banner {
                        name: speaker.machine.name
                        model: speaker.asleep ? Lang.tr("offline") : Lang.tr("4 GB-turbo")
                        status: speaker.asleep ? "" : speaker.machine.status
                    }
                    Question {
                        text: speaker.questions[0]
                    }
                    Answer {
                        idle: speaker.asleep
                        turn: speaker.travel * 6
                        Statement {
                            ink: speaker.tone(speaker.lead, Style.text)
                            text: speaker.asleep ? "Zzz…" : speaker.amount(speaker.lead)
                            remark: speaker.asleep ? Lang.tr("I am not responding, try again later.") : `${speaker.lead.caption}, ${speaker.stormy ? Lang.tr("I am at my limit.") : Lang.tr("all good.")}`
                        }
                    }
                    Question {
                        text: speaker.questions[1]
                    }
                    Answer {
                        idle: speaker.asleep
                        Repeater {
                            model: [...speaker.others, ...speaker.disks]
                            delegate: Bullet {
                                required property var modelData
                                label: modelData.label
                                value: modelData.summary
                                ratio: modelData.ratio
                                ink: speaker.tone(modelData, Style.accent)
                                valueInk: speaker.tone(modelData, Style.neutral)
                            }
                        }
                        Rectangle {
                            width: 11
                            height: 11
                            radius: 6
                            color: Style.text
                            scale: speaker.asleep ? 0.6 : 0.8 + 0.3 * Math.sin(speaker.travel)
                        }
                    }
                }
            }
        }
    }

    Override {
        slot: "promethee.popup"

        Panorama {
            id: coach
            readonly property PrometheeReport report: PrometheeReport {}
            implicitWidth: 340
            implicitHeight: talk.implicitHeight + 32 + 78
            radius: 20
            vitals: Promethee.vitals
            module: "promethee"

            Column {
                id: talk
                x: 16
                y: 16
                width: parent.width - 32
                spacing: 13

                Banner {
                    name: Style.skin.words.promethee
                    model: "5 Focus"
                    status: coach.report.stateLabel
                }
                Question {
                    text: !Promethee.available ? Lang.tr("Are you there?") : Promethee.session ? Lang.tr("How long have I been going?") : Lang.tr("Did I work well today?")
                }
                Answer {
                    idle: Promethee.vitals.asleep
                    turn: Promethee.elapsed * 30
                    Statement {
                        visible: Promethee.available
                        ink: Promethee.paused ? Style.muted : Style.text
                        text: coach.report.reading.headline.value
                        remark: [coach.report.reading.caption, coach.report.since, coach.report.context].filter(part => part).join(" · ")
                    }
                    KitLabel {
                        width: parent.width
                        visible: coach.report.notice !== ""
                        wrapMode: Text.WordWrap
                        color: Style.neutral
                        text: coach.report.notice
                    }
                    Row {
                        id: facts
                        visible: Promethee.available
                        width: parent.width
                        spacing: 8
                        Repeater {
                            model: coach.report.facts
                            delegate: Rectangle {
                                id: fact
                                required property var modelData
                                width: (facts.width - facts.spacing * (coach.report.facts.length - 1)) / coach.report.facts.length
                                height: 48
                                radius: 12
                                color: Style.skin.plate
                                border.width: 1
                                border.color: Style.skin.edge
                                Column {
                                    anchors.centerIn: parent
                                    width: parent.width - 16
                                    spacing: 2
                                    KitLabel {
                                        width: parent.width
                                        elide: Text.ElideRight
                                        font.pixelSize: 11
                                        color: Style.muted
                                        text: fact.modelData.label
                                    }
                                    KitLabel {
                                        width: parent.width
                                        elide: Text.ElideRight
                                        font.weight: Font.DemiBold
                                        text: fact.modelData.brief ?? fact.modelData.value
                                    }
                                }
                            }
                        }
                    }
                }
                Question {
                    visible: Promethee.profile !== null
                    text: Lang.tr("And my level?")
                }
                Answer {
                    visible: Promethee.profile !== null
                    Bullet {
                        label: Lang.tr("Level %1", Promethee.level.level)
                        value: Promethee.progress
                        ratio: Promethee.level.ratio
                    }
                    KitLabel {
                        color: Style.neutral
                        text: Lang.tr("%1 min left before level %2.", Promethee.level.minutesLeft, Promethee.level.level + 1)
                    }
                }
                Question {
                    visible: coach.report.topApps.length > 0
                    text: Lang.tr("Where did my time go?")
                }
                Answer {
                    visible: coach.report.topApps.length > 0
                    Repeater {
                        model: coach.report.topApps
                        delegate: Bullet {
                            required property var modelData
                            label: modelData.app ?? ""
                            value: Promethee.hoursMinutes(modelData.seconds ?? 0)
                            ratio: Promethee.trackedSeconds > 0 ? (modelData.seconds ?? 0) / Promethee.trackedSeconds : 0
                            ink: modelData.app === Promethee.window?.app ? Style.accent : Style.neutral
                        }
                    }
                }
            }
            Composer {
                hint: coach.report.hint
                action: Promethee.available ? Lang.tr("Dashboard") : ""
                idle: Promethee.vitals.asleep
            }
        }
    }

    Override {
        slot: "clock.popup"

        Panorama {
            id: planner
            implicitWidth: 340
            implicitHeight: talk.implicitHeight + 32 + 78
            radius: 20
            vitals: Clock.vitals
            module: "clock"

            Column {
                id: talk
                x: 16
                y: 16
                width: parent.width - 32
                spacing: 13

                Banner {
                    name: Clock.weekday
                    model: Clock.dayMonth
                    status: Lang.tr("Week %1", Clock.week)
                }
                Question {
                    text: Lang.tr("What time is it?")
                }
                Answer {
                    turn: Number(Clock.seconds) * 6
                    Statement {
                        text: Clock.time
                        remark: Lang.tr("Day %1, %2% of the day is gone.", Clock.dayOfYear, Math.round(Clock.dayRatio * 100))
                    }
                    Rectangle {
                        width: parent.width
                        height: month.implicitHeight + 24
                        radius: 14
                        color: Style.skin.plate
                        border.width: 1
                        border.color: Style.skin.edge
                        ClockCalendar {
                            id: month
                            x: 10
                            y: 12
                            width: parent.width - 20
                            curve: 9
                        }
                    }
                }
                Question {
                    text: Lang.tr("What do I have to do?")
                }
                Answer {
                    KitLabel {
                        visible: Clock.tasks.length === 0
                        height: 26
                        verticalAlignment: Text.AlignVCenter
                        text: Lang.tr("Nothing pending, enjoy.")
                    }
                    Repeater {
                        model: Clock.tasks.slice(0, 5)
                        delegate: KitLabel {
                            required property string modelData
                            width: parent.width
                            elide: Text.ElideRight
                            text: `•  ${modelData}`
                        }
                    }
                }
            }
            Composer {
                hint: Lang.tr("Up for %1", Clock.uptimeLabel)
                action: Lang.tr("Moon: %1", Clock.moon.toLowerCase())
            }
        }
    }

    Override {
        slot: "music.popup"

        Panorama {
            id: voice
            implicitWidth: 420
            implicitHeight: talk.implicitHeight + 32 + 78
            radius: 20
            vitals: Music.vitals
            module: "music"

            Column {
                id: talk
                x: 16
                y: 16
                width: parent.width - 32
                spacing: 13

                Banner {
                    name: Lang.tr("Music")
                    model: Lang.tr("voice mode")
                    status: Music.stateLabel
                }
                Question {
                    text: Music.available ? Lang.tr("What is this track?") : Lang.tr("Play some music")
                }
                Answer {
                    idle: !Music.playing
                    turn: Music.position * 40
                    Row {
                        visible: Music.available
                        width: parent.width
                        spacing: 14
                        MusicCover {
                            id: sleeve
                            width: 76
                            height: 76
                            radius: 14
                            grain: 1
                        }
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - sleeve.width - 14
                            spacing: 4
                            KitLabel {
                                width: parent.width
                                wrapMode: Text.Wrap
                                maximumLineCount: 2
                                elide: Text.ElideRight
                                font.pixelSize: 19
                                font.weight: Font.DemiBold
                                text: Music.title
                            }
                            KitLabel {
                                width: parent.width
                                elide: Text.ElideRight
                                color: Style.neutral
                                text: [Music.artist, Music.album].filter(part => part).join(" · ")
                            }
                        }
                    }
                    KitLabel {
                        visible: !Music.available
                        height: 26
                        verticalAlignment: Text.AlignVCenter
                        text: Lang.tr("Nothing is playing right now.")
                    }
                    Bullet {
                        visible: Music.timed
                        label: Music.elapsed
                        value: Music.total
                        ratio: Music.ratio
                    }
                }
                Item {
                    visible: Music.available
                    width: parent.width
                    height: 84
                    Row {
                        id: waveform
                        anchors.centerIn: parent
                        height: 80
                        spacing: 6
                        Repeater {
                            model: 24
                            delegate: Rectangle {
                                required property int index
                                y: (80 - height) / 2
                                width: 8
                                height: 8 + 72 * (Music.relief[index] ?? 0)
                                radius: 4
                                color: Music.playing ? Style.text : Style.muted
                                Behavior on height {
                                    NumberAnimation { duration: 90 }
                                }
                            }
                        }
                    }
                }
            }
            Composer {
                hint: Music.hint
                action: Lang.tr("Next")
                idle: !Music.playing
            }
        }
    }

    Override {
        slot: "crypto.popup"

        Panorama {
            id: broker
            readonly property var holdings: Crypto.portfolio
            implicitWidth: 420
            implicitHeight: talk.implicitHeight + 32 + 88
            radius: 20
            vitals: Crypto.vitals
            relief: Crypto.series.length > 1 ? Crypto.series : [Crypto.vitals.level]
            module: "crypto"

            Column {
                id: talk
                x: 16
                y: 16
                width: parent.width - 32
                spacing: 13

                Banner {
                    name: Style.skin.words.crypto
                    model: "o1 Hodl"
                    status: Crypto.stale ? Lang.tr("Offline") : Lang.tr("24 h")
                }
                Question {
                    text: Lang.tr("How much is %1 worth?", Crypto.active?.name ?? Crypto.symbol)
                }
                Answer {
                    idle: Crypto.stale
                    Item {
                        width: parent.width
                        height: price.height
                        Statement {
                            id: price
                            ink: Crypto.stale ? Style.muted : Style.text
                            text: Crypto.loading ? "…" : Crypto.price
                            remark: !Crypto.quoted ? Lang.tr("Let me check.") : Crypto.change < 0 ? Lang.tr("It is down over 24 h, breathe.") : Lang.tr("It is climbing over 24 h, relax.")
                        }
                        KitLabel {
                            anchors.right: parent.right
                            y: 12
                            font.pixelSize: 20
                            font.weight: Font.DemiBold
                            color: Style.trendColor(Crypto.trend)
                            text: Crypto.percent
                        }
                    }
                    Rectangle {
                        visible: Crypto.series.length > 1
                        width: parent.width
                        height: 84
                        radius: 14
                        color: Style.skin.plate
                        border.width: 1
                        border.color: Style.skin.edge
                        CryptoSparkline {
                            anchors.fill: parent
                            anchors.margins: 12
                            series: Crypto.series
                            stroke: Style.trendColor(Crypto.trend)
                            thickness: 2
                        }
                    }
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
                }
                Question {
                    visible: Crypto.coins.length > 0
                    text: Lang.tr("And the others?")
                }
                Answer {
                    visible: Crypto.coins.length > 0
                    idle: Crypto.stale
                    CryptoCells {
                        anchors.right: parent.right
                        labels: Crypto.periods
                    }
                    Repeater {
                        model: Crypto.coins
                        delegate: Item {
                            id: quote
                            required property var modelData
                            width: parent.width
                            height: 20
                            CryptoCoinIcon {
                                coin: quote.modelData
                                size: 20
                            }
                            KitLabel {
                                x: 30
                                anchors.verticalCenter: parent.verticalCenter
                                font.weight: Font.DemiBold
                                color: quote.modelData.active ? Style.accent : Style.text
                                text: quote.modelData.symbol
                            }
                            KitLabel {
                                anchors.right: changes.left
                                anchors.verticalCenter: parent.verticalCenter
                                text: quote.modelData.price
                            }
                            CryptoCells {
                                id: changes
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                labels: [quote.modelData.change_1h, quote.modelData.change_24h, quote.modelData.change_7d]
                                tones: labels.map(label => Crypto.toneOf(label))
                            }
                        }
                    }
                }
                Question {
                    visible: broker.holdings !== null
                    text: Lang.tr("And how much am I worth?")
                }
                Answer {
                    visible: broker.holdings !== null
                    Statement {
                        text: broker.holdings?.total ?? ""
                        remark: Lang.tr("%1 %2 over 24 h", broker.holdings?.change_24h ?? "", broker.holdings?.change_24h_pct ?? "")
                    }
                    Repeater {
                        model: broker.holdings?.positions ?? []
                        delegate: Bullet {
                            required property var modelData
                            label: `${modelData.symbol}  ${modelData.quantity}`
                            value: modelData.value
                            ratio: modelData.share ?? 0
                            ink: modelData.color
                        }
                    }
                }
            }
            Composer {
                hint: Lang.tr("Wheel: next")
                action: Lang.tr("Right click: chart")
                idle: Crypto.stale
            }
        }
    }

    Override {
        slot: "promethee.mark"

        BarMark {
            antialiasing: true
            smooth: true
            onDrawn: context => {
                context.fillStyle = lit ? "#19c37d" : "#5b6460";
                context.beginPath();
                context.roundedRect(3, 3, 38, 26, 12, 12);
                context.fill();
                context.beginPath();
                context.moveTo(10, 24);
                context.lineTo(8, 35);
                context.lineTo(21, 27);
                context.fill();
                for (let index = 0; index < 3; index++) {
                    const lift = lit ? Math.max(0, Math.sin(time * 0.55 - index * 0.9)) * 4 : 0;
                    context.fillStyle = "#ffffff";
                    context.beginPath();
                    context.arc(13 + index * 9, 17 - lift, 3, 0, Math.PI * 2);
                    context.fill();
                }
            }
        }
    }

    Override {
        slot: "crypto.mark"

        BarMark {
            antialiasing: true
            smooth: true
            onDrawn: context => {
                context.lineWidth = 3;
                for (let index = 0; index < 6; index++) {
                    const angle = index * Math.PI / 3 + time * 0.03;
                    context.fillStyle = index % 2 ? "#19c37d" : "#12a267";
                    context.beginPath();
                    context.arc(22 + 8 * Math.cos(angle), 18 + 8 * Math.sin(angle), 9, 0, Math.PI * 2);
                    context.fill();
                }
                context.fillStyle = "#0f8a58";
                context.beginPath();
                context.arc(22, 18, 12, 0, Math.PI * 2);
                context.fill();
                engrave(context, "#ffffff");
            }
        }
    }

    Override {
        slot: "bar.world"

        BarWorld {
            antialiasing: true
            smooth: true

            function pill(context, x, y, breadth, height, radius) {
                context.beginPath();
                context.roundedRect(x, y, breadth, height, radius, radius);
                context.fill();
            }

            onDrawn: context => {
                const travelled = drift * 0.7;
                const gap = 46;
                const count = Math.ceil(height / gap) + 1;
                for (let slot = 0; slot < count; slot++) {
                    const place = slot * gap - travelled % gap;
                    const message = slot + Math.floor(travelled / gap);
                    const asked = message % 2 === 0;
                    const breadth = 26 + scatter(message) * 16;
                    const lines = scatter(message + 9) > 0.5 ? 3 : 2;
                    const x = asked ? 60 - breadth : 4;
                    context.fillStyle = asked ? "#3d3d3d" : Qt.alpha("#19c37d", 0.9);
                    pill(context, x, place, breadth, 8 + lines * 7, 7);
                    context.fillStyle = asked ? "#a8a8a8" : "#eafff5";
                    for (let line = 0; line < lines; line++) {
                        const written = asked ? 1 : Math.max(0, Math.min(1, (height - place) / 260 * lines - line));
                        if (written > 0)
                            pill(context, x + 6, place + 6 + line * 7, (breadth - 12) * (line === lines - 1 ? 0.6 : 1) * written, 3, 1.5);
                    }
                }
            }
        }
    }

    Override {
        slot: "overview.realm"

        Circuit {
            board: "#0f2b22"
            copper: "#c89b45"
            resin: "#171717"
            pulses: ["#19c37d", "#ffffff"]
            silkscreen: "175 000 000 000 PARAMETERS"
        }
    }

    scene: PixelScene {
        property real typed: 60
        property real turned: 0
        readonly property int lineCount: 2 + Math.round(level * 4)
        readonly property int lineWidth: 50

        function paintBlossom(context) {
            const centreX = 73;
            const centreY = 12;
            for (let y = -11; y <= 11; y++) {
                for (let x = -11; x <= 11; x++) {
                    const distance = Math.hypot(x, y);
                    const angle = Math.atan2(y, x) + turned;
                    const outer = 7.2 + 3.2 * Math.abs(Math.cos(angle * 3));
                    const inner = 3.4 + 1.4 * Math.cos(angle * 6);
                    const spoke = distance > inner && distance < outer && Math.abs(Math.sin(angle * 3 + distance * 0.22)) < 0.2;
                    if (Math.abs(distance - outer) < 0.8 || Math.abs(distance - inner) < 0.6 || spoke)
                        paintPixels(context, centreX + x, centreY + y, 1, Math.abs(distance - outer) < 0.8 ? tint : blend(Style.card, tint, 0.6));
                }
            }
        }

        function paintAnswer(context) {
            const total = lineCount * lineWidth;
            const shown = asleep ? 0 : typed % (total + 30);
            for (let line = 0; line < lineCount; line++) {
                const y = 2 + line * 4;
                let x = 0;
                for (let word = 0; x < lineWidth; word++) {
                    const length = 2 + Math.floor(scatter(line * 17 + word + Math.floor(typed / (total + 30)) * 5) * 7);
                    const visible = Math.min(length, lineWidth - x, shown - line * lineWidth - x);
                    if (visible > 0)
                        paintBlock(context, 3 + x, y, visible, 2, word % 5 === 2 ? tint : Style.muted);
                    x += length + 2;
                }
            }
            const cursor = Math.min(shown, total - 1);
            if (time % 10 < 6)
                paintBlock(context, 3 + cursor % lineWidth, 1 + Math.floor(cursor / lineWidth) * 4, 2, 3, Style.text);
        }

        onAdvanced: {
            typed += asleep ? 0 : 0.8 + agitation * 5;
            turned += asleep ? 0 : 0.015 + agitation * 0.12;
        }
        onDrawn: context => {
            paintAnswer(context);
            paintBlossom(context);
            if (asleep)
                paintSnore(context, 82, 5);
        }
    }
}
