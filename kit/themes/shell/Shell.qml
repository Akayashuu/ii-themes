import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.modules.common
import qs.modules.kit.core
import qs.modules.kit.crypto
import qs.modules.kit.machines
import qs.modules.kit.overview
import qs.modules.kit.promethee
import qs.services

Theme {
    id: theme
    followsShell: true
    card: Appearance.m3colors.m3surfaceContainer
    accent: Appearance.m3colors.m3primary
    text: Appearance.m3colors.m3onSurface
    focalHeight: 185
    inset: Appearance.m3colors.m3surfaceContainerHighest
    band: Appearance.m3colors.m3surfaceContainerHigh
    track: Appearance.colors.colOutlineVariant
    line: Appearance.colors.colOutlineVariant
    muted: Appearance.m3colors.m3onSurfaceVariant
    neutral: Appearance.m3colors.m3secondary
    faint: Appearance.m3colors.m3outline
    alert: Appearance.m3colors.m3error
    positive: Appearance.m3colors.m3primary
    family: Appearance.font.family.main
    definition: 1440

    readonly property var hues: [Appearance.m3colors.m3primary, Appearance.m3colors.m3tertiary, Appearance.m3colors.m3secondary]

    skin: Skin {
        plate: theme.band
        edge: "transparent"
        ink: theme.text
        dim: theme.muted
        glow: theme.accent
        sky: theme.text
        skyDim: theme.muted
        skyShade: "transparent"
        border: 0
        radius: 16
        words: ({
            promethee: Lang.tr("Focus"),
            level: Lang.tr("Level"),
            apps: Lang.tr("Today's apps"),
            crypto: Lang.tr("24 h"),
            coins: Lang.tr("Watched"),
            portfolio: Lang.tr("Portfolio")
        })
    }

    component Ring: Canvas {
        property int place: 0
        property real ratio: 0
        property real sweep: ratio
        property color hue: Style.accent

        Behavior on sweep {
            NumberAnimation { duration: 600; easing.type: Easing.OutCubic }
        }
        onSweepChanged: requestPaint()
        onHueChanged: requestPaint()
        onPaint: {
            const context = getContext("2d");
            const radius = width / 2 - 8 - place * 18;
            const arc = (ink, turn) => {
                context.strokeStyle = ink;
                context.beginPath();
                context.arc(width / 2, height / 2, radius, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * turn);
                context.stroke();
            };
            context.reset();
            context.lineWidth = 13;
            context.lineCap = "round";
            arc(Style.card, 1);
            arc(Qt.alpha(hue, 0.18), 1);
            if (sweep > 0)
                arc(hue, Math.min(0.999, sweep));
        }
    }

    component Chip: Rectangle {
        id: chip
        property string label
        property string figure
        property color dot: Style.accent
        property color ink: Style.text
        height: 44
        radius: 14
        color: Style.band

        Rectangle {
            x: 10
            y: 11
            width: 7
            height: 7
            radius: 4
            color: chip.dot
        }
        KitLabel {
            x: 22
            y: 6
            width: parent.width - 28
            elide: Text.ElideRight
            font.pixelSize: 12
            color: Style.muted
            text: chip.label
        }
        KitLabel {
            x: 10
            y: 22
            width: parent.width - 16
            elide: Text.ElideRight
            font.pixelSize: 13
            color: chip.ink
            text: chip.figure
        }
    }

    component Shelf: ClippingRectangle {
        id: shelf
        property string label
        property string figure
        property string icon
        property real ratio: 0
        property bool hot: false
        property color fill: hot ? Appearance.m3colors.m3errorContainer : Appearance.m3colors.m3secondaryContainer
        height: 32
        radius: 16
        color: Style.band

        Rectangle {
            width: parent.width * shelf.ratio
            height: parent.height
            radius: 16
            color: shelf.fill
        }
        IconImage {
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            visible: shelf.icon !== ""
            source: shelf.icon
            implicitSize: 20
        }
        KitLabel {
            x: shelf.icon ? 36 : 14
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - x - tally.width - 24
            elide: Text.ElideRight
            font.pixelSize: 13
            text: shelf.label
        }
        KitLabel {
            id: tally
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: 13
            text: shelf.figure
        }
    }

    component Card: Rectangle {
        default property alias content: stack.data
        property alias spacing: stack.spacing
        implicitHeight: stack.implicitHeight + 24
        radius: 16
        color: Style.band

        Column {
            id: stack
            x: 14
            y: 12
            width: parent.width - 28
            spacing: 6
        }
    }

    component Footer: Item {
        id: footer
        property string hint
        property string action
        height: 18

        KitLabel {
            x: 4
            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: 12
            color: Style.muted
            text: footer.hint
        }
        KitLabel {
            anchors.right: parent.right
            anchors.rightMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: 12
            font.weight: Font.Medium
            color: Style.accent
            text: footer.action
        }
    }

    component Wave: Canvas {
        property color hue
        property real strength: 0.2
        property var crest: x => 0
        property string cue
        property bool lined: false
        onCueChanged: requestPaint()
        onHueChanged: requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            const context = getContext("2d");
            const trace = () => {
                context.beginPath();
                context.moveTo(-2, crest(0));
                for (let x = 0; x <= width + 2; x += 2)
                    context.lineTo(x, crest(x));
            };
            const wash = context.createLinearGradient(0, 90, 0, height);
            context.reset();
            wash.addColorStop(0, Qt.alpha(hue, strength));
            wash.addColorStop(1, Qt.alpha(hue, strength * 0.12));
            trace();
            context.lineTo(width + 2, height);
            context.lineTo(-2, height);
            context.closePath();
            context.fillStyle = wash;
            context.fill();
            if (!lined)
                return;
            trace();
            context.lineWidth = 2.5;
            context.lineJoin = "round";
            context.strokeStyle = hue;
            context.stroke();
        }
    }

    Override {
        slot: "kit.meter"

        Rectangle {
            required property real ratio
            required property color ink
            radius: height / 2
            color: Qt.alpha(ink, 0.18)

            Rectangle {
                width: Math.max(ratio > 0 ? height : 0, parent.width * ratio)
                height: parent.height
                radius: height / 2
                color: parent.ink
            }
        }
    }

    Override {
        slot: "kit.wallpaper"

        World {
            id: ocean

            Repeater {
                model: 5
                delegate: Wave {
                    required property int index
                    readonly property int period: 1400 + index * 260
                    x: -ocean.wrap(ocean.travel * (0.7 + index * 0.5) + index * 330, period)
                    y: ocean.height * (0.3 + index * 0.13)
                    width: ocean.width + period
                    height: ocean.height - y
                    hue: theme.hues[index % 3]
                    strength: 0.16 + index * 0.035
                    crest: x => 90 + 58 * Math.sin(x / period * Math.PI * 2) + 22 * Math.sin(x / period * Math.PI * 4 + index)
                }
            }
        }
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: tide
            readonly property bool crypto: module === "crypto"
            readonly property int period: 420
            readonly property color hue: crypto ? Style.trendColor(Crypto.trend) : tint

            Wave {
                visible: !tide.crypto
                x: -tide.wrap(tide.travel * 0.8, tide.period)
                width: tide.width + tide.period
                height: tide.height
                hue: Appearance.m3colors.m3tertiary
                strength: 0.12
                cue: tide.outline
                crest: x => tide.horizon + 12 + 18 * Math.sin(x / tide.period * Math.PI * 2) + 8 * Math.sin(x / tide.period * Math.PI * 4 + 1)
            }
            Wave {
                anchors.fill: parent
                hue: tide.hue
                strength: tide.crypto ? 0.34 : 0.2
                lined: tide.crypto
                cue: tide.outline
                crest: x => tide.surfaceAt(x)
            }
        }
    }

    Override {
        slot: "promethee.popup"

        Panorama {
            id: session
            readonly property PrometheeReport report: PrometheeReport {}
            implicitWidth: 330
            implicitHeight: sheet.y + sheet.implicitHeight + 14
            radius: Appearance.rounding.normal
            vitals: Promethee.vitals
            module: "promethee"

            KitIcon {
                x: 18
                y: 18
                iconSize: 22
                color: Style.accent
                name: "local_fire_department"
            }
            KitLabel {
                x: 50
                y: 18
                font.pixelSize: 17
                font.weight: Font.Medium
                text: Style.skin.word("promethee", "")
            }
            KitLabel {
                anchors.right: parent.right
                anchors.rightMargin: 18
                y: 21
                font.pixelSize: 13
                color: Promethee.running ? Style.accent : Style.muted
                text: session.report.stateLabel
            }

            Item {
                id: dial
                x: (parent.width - width) / 2
                y: 58
                width: 204
                height: 204

                Ring {
                    anchors.fill: parent
                    ratio: Promethee.profile ? Promethee.level.ratio : 0
                    hue: theme.hues[0]
                }
                Ring {
                    anchors.fill: parent
                    place: 1
                    ratio: session.report.focusShare / 100
                    hue: theme.hues[1]
                }
                Column {
                    anchors.centerIn: parent
                    spacing: 1

                    KitLabel {
                        anchors.horizontalCenter: parent.horizontalCenter
                        font.pixelSize: text.length > 6 ? 27 : 30
                        font.weight: Font.Medium
                        color: Promethee.paused ? Style.muted : Style.text
                        text: Promethee.available ? session.report.reading.headline.value : "--"
                    }
                    KitLabel {
                        anchors.horizontalCenter: parent.horizontalCenter
                        visible: Promethee.available
                        font.pixelSize: 12
                        color: Style.muted
                        text: session.report.since
                    }
                }
            }

            Column {
                id: sheet
                x: 16
                y: dial.y + dial.height + 14
                width: parent.width - 32
                spacing: 8

                Column {
                    width: parent.width
                    visible: Promethee.available
                    spacing: 2
                    bottomPadding: 4

                    KitLabel {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        font.pixelSize: 16
                        font.weight: Font.Medium
                        text: session.report.reading.caption
                    }
                    KitLabel {
                        width: parent.width
                        visible: Promethee.profile !== null
                        horizontalAlignment: Text.AlignHCenter
                        font.pixelSize: 12
                        color: Style.muted
                        text: `${Style.skin.word("level", "")} ${Promethee.level.level} · ${Promethee.progress}`
                    }
                }

                Row {
                    id: facts
                    visible: Promethee.available
                    width: parent.width
                    spacing: 6

                    Repeater {
                        model: session.report.facts
                        delegate: Chip {
                            required property var modelData
                            required property int index
                            width: (facts.width - facts.spacing * (session.report.facts.length - 1)) / session.report.facts.length
                            label: modelData.label
                            figure: modelData.brief ?? modelData.value
                            dot: theme.hues[index % 3]
                        }
                    }
                }

                Repeater {
                    model: session.report.topApps
                    delegate: Shelf {
                        required property var modelData
                        readonly property bool live: modelData.app === (Promethee.window?.app ?? "")
                        width: sheet.width
                        label: modelData.app ?? ""
                        icon: Quickshell.iconPath(AppSearch.guessIcon(modelData.app ?? ""), true)
                        figure: Promethee.hoursMinutes(modelData.seconds ?? 0)
                        ratio: Promethee.trackedSeconds > 0 ? (modelData.seconds ?? 0) / Promethee.trackedSeconds : 0
                        fill: live ? Appearance.m3colors.m3primaryContainer : Appearance.m3colors.m3secondaryContainer
                    }
                }

                Card {
                    visible: session.report.notice !== ""
                    width: parent.width
                    color: Promethee.available && !Promethee.authenticated ? Appearance.m3colors.m3errorContainer : Style.band

                    KitLabel {
                        width: parent.width
                        wrapMode: Text.WordWrap
                        font.pixelSize: 13
                        text: session.report.notice
                    }
                }

                Footer {
                    width: parent.width
                    hint: session.report.hint
                    action: Promethee.available ? Lang.tr("Dashboard →") : ""
                }
            }
        }
    }

    Override {
        slot: "crypto.popup"

        Panorama {
            id: market
            readonly property var headline: Crypto.splitPrice(Crypto.price)
            implicitWidth: 420
            implicitHeight: ledger.y + ledger.implicitHeight + 14
            radius: Appearance.rounding.normal
            vitals: Crypto.vitals
            module: "crypto"
            relief: Crypto.series.length > 1 ? Crypto.series.map(value => 0.05 + 0.8 * value) : [Crypto.vitals.level]

            CryptoCoinIcon {
                x: 18
                y: 17
                visible: Crypto.active !== null
                coin: Crypto.active ?? ({})
                size: 24
            }
            KitLabel {
                x: Crypto.active ? 52 : 18
                y: 18
                font.pixelSize: 17
                font.weight: Font.Medium
                text: Crypto.active?.name ?? Crypto.symbol
            }
            KitLabel {
                anchors.right: parent.right
                anchors.rightMargin: 18
                y: 21
                font.pixelSize: 13
                color: Style.muted
                text: Crypto.stale ? Lang.tr("Offline") : Style.skin.word("crypto", "")
            }
            Row {
                x: 18
                y: 48
                visible: !Crypto.loading
                spacing: 6

                KitLabel {
                    id: price
                    font.pixelSize: 36
                    font.weight: Font.Medium
                    color: Crypto.stale ? Style.muted : Style.text
                    text: market.headline.value
                }
                KitLabel {
                    anchors.baseline: price.baseline
                    font.pixelSize: 18
                    color: Style.muted
                    text: market.headline.unit
                }
            }
            Rectangle {
                anchors.right: parent.right
                anchors.rightMargin: 18
                y: 54
                visible: !Crypto.loading
                width: move.width + 24
                height: 32
                radius: 16
                color: Qt.alpha(Style.trendColor(Crypto.trend), 0.18)

                KitLabel {
                    id: move
                    anchors.centerIn: parent
                    font.pixelSize: 15
                    font.weight: Font.Medium
                    color: Style.trendColor(Crypto.trend)
                    text: Crypto.percent
                }
            }

            Column {
                id: ledger
                x: 16
                y: 226
                width: parent.width - 32
                spacing: 8

                Repeater {
                    model: Crypto.alerts
                    delegate: Card {
                        id: warning
                        required property var modelData
                        width: ledger.width
                        color: Appearance.m3colors.m3errorContainer

                        KitLabel {
                            width: parent.width
                            elide: Text.ElideRight
                            font.pixelSize: 13
                            color: Appearance.m3colors.m3onErrorContainer
                            text: warning.modelData.title
                        }
                    }
                }

                Card {
                    visible: Crypto.coins.length > 0
                    width: parent.width
                    spacing: 8

                    Item {
                        width: parent.width
                        height: 16

                        KitLabel {
                            font.pixelSize: 12
                            color: Style.muted
                            text: Style.skin.word("coins", "")
                        }
                        CryptoCells {
                            anchors.right: parent.right
                            labels: Crypto.periods
                            tones: labels.map(() => Style.muted)
                        }
                    }
                    Repeater {
                        model: Crypto.coins
                        delegate: Item {
                            id: coin
                            required property var modelData
                            readonly property int weight: modelData.active ? Font.DemiBold : Font.Normal
                            width: parent.width
                            height: 22

                            CryptoCoinIcon {
                                anchors.verticalCenter: parent.verticalCenter
                                coin: coin.modelData
                                size: 20
                            }
                            KitLabel {
                                x: 28
                                anchors.verticalCenter: parent.verticalCenter
                                font.weight: coin.weight
                                color: coin.modelData.active ? Style.accent : Style.text
                                text: coin.modelData.symbol
                            }
                            CryptoSparkline {
                                x: 72
                                y: 3
                                width: 60
                                height: 16
                                series: coin.modelData.series
                                stroke: Crypto.toneOf(coin.modelData.change_24h)
                                thickness: 1.6
                            }
                            KitLabel {
                                anchors.right: changes.left
                                anchors.verticalCenter: parent.verticalCenter
                                font.pixelSize: 13
                                font.weight: coin.weight
                                text: coin.modelData.price
                            }
                            CryptoCells {
                                id: changes
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                labels: [coin.modelData.change_1h, coin.modelData.change_24h, coin.modelData.change_7d]
                                tones: labels.map(label => Crypto.toneOf(label))
                            }
                        }
                    }
                }

                Card {
                    id: vault
                    readonly property var holdings: Crypto.portfolio
                    visible: holdings !== null
                    width: parent.width

                    Item {
                        width: parent.width
                        height: 26

                        KitLabel {
                            font.pixelSize: 20
                            font.weight: Font.Medium
                            text: vault.holdings?.total ?? ""
                        }
                        KitLabel {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            font.pixelSize: 13
                            color: Crypto.toneOf(vault.holdings?.change_24h_pct ?? "")
                            text: `${vault.holdings?.change_24h ?? ""} ${vault.holdings?.change_24h_pct ?? ""}`
                        }
                    }
                    Repeater {
                        model: vault.holdings?.positions ?? []
                        delegate: Shelf {
                            required property var modelData
                            width: parent.width
                            height: 28
                            color: Style.inset
                            fill: Qt.alpha(modelData.color, 0.4)
                            ratio: modelData.share ?? 0
                            label: `${modelData.symbol}  ${modelData.quantity ?? ""}`
                            figure: modelData.value ?? ""
                        }
                    }
                }

                Footer {
                    width: parent.width
                    hint: Lang.tr("Wheel: next")
                    action: Lang.tr("Right click: chart →")
                }
            }
        }
    }

    Override {
        slot: "machines.popup"

        MachineStage {
            radius: Appearance.rounding.normal
            gap: 0

            MachineWorld {
                id: home
                implicitWidth: 300
                readonly property int needed: shelves.y + shelves.height + 16
                implicitHeight: Settings.values.layout === "rows" ? needed : Math.max(462, needed)
                readonly property var gauges: [lead, ...others].slice(0, 3)

                KitIcon {
                    id: glyph
                    x: 18
                    y: 18
                    iconSize: 22
                    color: Style.accent
                    name: home.machine.icon
                }
                KitLabel {
                    x: 50
                    y: 18
                    font.pixelSize: 17
                    font.weight: Font.Medium
                    text: home.machine.name
                }
                KitLabel {
                    anchors.right: parent.right
                    anchors.rightMargin: 18
                    y: 21
                    font.pixelSize: 13
                    color: Style.muted
                    text: home.machine.status
                }

                Item {
                    id: rings
                    x: (parent.width - width) / 2
                    y: 58
                    width: 204
                    height: 204
                    Repeater {
                        model: home.gauges
                        delegate: Ring {
                            required property var modelData
                            required property int index
                            anchors.fill: parent
                            place: index
                            ratio: modelData.ratio
                            hue: home.asleep ? Style.track : home.tone(modelData, theme.hues[index])
                        }
                    }
                    Column {
                        anchors.centerIn: parent
                        KitLabel {
                            anchors.horizontalCenter: parent.horizontalCenter
                            font.pixelSize: 30
                            font.weight: Font.Medium
                            color: home.tone(home.lead, Style.text)
                            text: home.lead.headline.value
                        }
                        KitLabel {
                            anchors.horizontalCenter: parent.horizontalCenter
                            font.pixelSize: 12
                            color: Style.muted
                            text: home.lead.figures.length > 1 ? `/ ${home.lead.figures[1]} ${home.lead.headline.unit}` : home.lead.headline.unit
                        }
                    }
                }

                Column {
                    id: shelves
                    x: 16
                    y: rings.y + rings.height + 14
                    width: parent.width - 32
                    spacing: 6
                    Row {
                        spacing: 6
                        Repeater {
                            model: home.gauges
                            delegate: Chip {
                                required property var modelData
                                required property int index
                                width: (shelves.width - 6 * (home.gauges.length - 1)) / home.gauges.length
                                label: modelData.label
                                figure: home.share(modelData)
                                dot: home.tone(modelData, theme.hues[index])
                                ink: home.tone(modelData, Style.text)
                            }
                        }
                    }
                    Repeater {
                        model: home.disks
                        delegate: Shelf {
                            required property var modelData
                            width: shelves.width
                            label: modelData.label
                            figure: modelData.summary
                            ratio: modelData.ratio
                            hot: modelData.warning
                        }
                    }
                }
            }
        }
    }

    Override {
        slot: "overview.realm"

        Circuit {
            pulses: theme.hues
        }
    }
}
