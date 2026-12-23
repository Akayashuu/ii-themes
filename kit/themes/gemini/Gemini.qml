import QtQuick
import qs.modules.kit.core
import qs.modules.kit.overview
import qs.modules.kit.machines
import qs.modules.kit.promethee
import qs.modules.kit.crypto

Theme {
    id: theme
    card: "#0e1118"
    accent: "#6c9bff"
    text: "#e3e8f4"
    focalHeight: 135
    outlook: "promethee"
    pixelated: false

    readonly property var spectrum: ["#4f8dff", "#7d83f0", "#a878d8", "#d96f8c", "#f2a65a"]
    readonly property var dawn: ["#8fb4ff", "#a9a4ff", "#cf9bee", "#f59bb0", "#ffc389"]
    readonly property var embers: ["#c22f4c", "#ff5f6d", "#ff8f7a"]
    readonly property var ashes: ["#4b5261", "#6b7382", "#8a91a0"]

    skin: Skin {
        frame: theme.spectrum
        plate: "#c7171d33"
        edge: "#22ffffff"
        ink: "#eef2fc"
        dim: "#a3adc6"
        glow: "#a9c1ff"
        sky: "#ffffff"
        skyDim: "#b9c3dd"
        border: 1
        radius: 20
        padding: 14
        gap: 9
        clearing: 226
        words: ({
            music: Lang.tr("Harmonies"),
            day: Lang.tr("The day"),
            tasks: Lang.tr("To do"),
            promethee: "Double focus",
            level: Lang.tr("Magnitude"),
            apps: Lang.tr("Today's constellation"),
            crypto: Lang.tr("24 h ephemeris"),
            coins: Lang.tr("Tracked stars"),
            portfolio: Lang.tr("Milky Way")
        })
    }

    component Star: Canvas {
        property var inks: theme.spectrum
        property real pinch: 0.2
        readonly property var look: [inks, pinch, width]
        height: width
        onLookChanged: requestPaint()
        onPaint: {
            const context = getContext("2d");
            context.reset();
            const half = width / 2;
            const waist = half * pinch;
            const paint = context.createLinearGradient(width * 0.22, height * 0.78, width * 0.78, height * 0.22);
            inks.forEach((ink, index) => paint.addColorStop(index / (inks.length - 1), ink));
            context.fillStyle = paint;
            context.translate(half, half);
            context.beginPath();
            context.moveTo(0, -half);
            context.bezierCurveTo(waist * 0.5, -waist, waist, -waist * 0.5, half, 0);
            context.bezierCurveTo(waist, waist * 0.5, waist * 0.5, waist, 0, half);
            context.bezierCurveTo(-waist * 0.5, waist, -waist, waist * 0.5, -half, 0);
            context.bezierCurveTo(-waist, -waist * 0.5, -waist * 0.5, -waist, 0, -half);
            context.fill();
        }
    }

    component Iridescent: Canvas {
        id: script
        property string text: ""
        property int size: 46
        property var inks: theme.dawn
        readonly property var look: [text, size, inks, gauge.font.family, width]
        implicitWidth: Math.ceil(gauge.implicitWidth) + 4
        implicitHeight: Math.ceil(gauge.implicitHeight)
        onLookChanged: requestPaint()
        onPaint: {
            const context = getContext("2d");
            context.reset();
            const paint = context.createLinearGradient(0, 0, width, 0);
            inks.forEach((ink, index) => paint.addColorStop(index / (inks.length - 1), ink));
            context.fillStyle = paint;
            context.font = `bold ${size}px "${gauge.font.family}"`;
            context.textBaseline = "alphabetic";
            context.fillText(text, 0, gauge.baselineOffset);
        }

        KitLabel {
            id: gauge
            visible: false
            font.pixelSize: script.size
            font.weight: Font.Bold
            text: script.text
        }
    }

    component Masthead: Item {
        id: masthead
        property string title: ""
        property string status: ""
        property bool dull: false
        property bool starred: true
        x: 18
        y: 16
        width: parent.width - 36
        height: 26

        Star {
            visible: masthead.starred
            anchors.verticalCenter: parent.verticalCenter
            width: 22
            inks: masthead.dull ? theme.ashes : theme.spectrum
        }
        KitLabel {
            x: 30
            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: 16
            font.weight: Font.DemiBold
            text: masthead.title
        }
        Rectangle {
            anchors.right: parent.right
            width: condition.implicitWidth + 24
            height: parent.height
            radius: height / 2
            color: Style.skin.plate
            border.width: 1
            border.color: Style.skin.edge

            KitLabel {
                id: condition
                anchors.centerIn: parent
                font.pixelSize: 12
                font.weight: Font.Medium
                color: Style.skin.skyDim
                text: masthead.status
            }
        }
    }

    component Composer: Rectangle {
        id: composer
        property string hint: ""
        property string action: ""
        property bool dull: false
        width: parent.width
        height: 44
        radius: 22
        color: Style.skin.plate
        border.width: 1
        border.color: Style.skin.edge

        KitLabel {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: 12
            color: Style.skin.dim
            text: composer.hint
        }
        KitLabel {
            anchors.right: seal.left
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: 12
            font.weight: Font.DemiBold
            color: Style.skin.glow
            text: composer.action
        }
        Rectangle {
            id: seal
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            width: 32
            height: 32
            radius: 16
            color: "#2a3355"

            Star {
                anchors.centerIn: parent
                width: 20
                inks: composer.dull ? theme.ashes : theme.spectrum
            }
        }
    }

    Override {
        slot: "kit.plate"

        Rectangle {
            required property int place
            required property bool hot
            required property string title
            radius: Style.skin.radius
            color: Style.skin.plate
            border.width: 1
            border.color: hot ? Style.alert : Style.skin.edge
        }
    }

    Override {
        slot: "kit.meter"

        Item {
            id: comet
            required property real ratio
            required property color ink
            readonly property bool iridescent: Qt.colorEqual(ink, Style.skin.glow)

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: comet.width
                height: 5
                radius: 2.5
                color: Qt.alpha(comet.ink, 0.16)
            }
            Item {
                id: trail
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(comet.ratio > 0 ? 8 : 0, comet.width * comet.ratio)
                height: 5
                clip: true

                Rectangle {
                    width: comet.width
                    height: 5
                    radius: 2.5
                    color: Qt.alpha(comet.ink, 0.75)
                    gradient: comet.iridescent ? rays : null

                    Gradient {
                        id: rays
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: theme.spectrum[0] }
                        GradientStop { position: 0.25; color: theme.spectrum[1] }
                        GradientStop { position: 0.5; color: theme.spectrum[2] }
                        GradientStop { position: 0.75; color: theme.spectrum[3] }
                        GradientStop { position: 1; color: theme.spectrum[4] }
                    }
                }
            }
            Star {
                visible: comet.iridescent && comet.ratio > 0
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: trail.right
                width: 17
                inks: ["#ffffff", "#ffffff"]
            }
        }
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: firmament
            readonly property bool twinned: module === "machines"
            readonly property bool charted: module === "crypto"
            readonly property var inks: asleep ? theme.ashes : stormy ? theme.embers : theme.spectrum
            readonly property var asterism: twinned ? bridges() : charted ? [] : twins
            readonly property var twins: [
                { x: 0.7, y: 66, size: 17, links: [1, 2] },
                { x: 0.88, y: 74, size: 19, links: [3] },
                { x: 0.72, y: 92, size: 9, links: [3, 4] },
                { x: 0.86, y: 98, size: 9, links: [5] },
                { x: 0.69, y: 122, size: 11, links: [6] },
                { x: 0.88, y: 126, size: 11, links: [7] },
                { x: 0.65, y: 148, size: 8, links: [] },
                { x: 0.94, y: 150, size: 8, links: [] }
            ]
            horizon: twinned ? 176 : charted ? 156 : 184
            swing: twinned ? 34 : charted ? 84 : 26

            function bridges() {
                const nodes = [];
                for (let seam = 0; seam <= stations; seam++) {
                    const start = nodes.length;
                    const next = start + (seam < stations ? 4 : 0);
                    const at = seam / stations;
                    nodes.push({ x: at - 24 / width, y: 76, size: 13, links: [start + 1] });
                    nodes.push({ x: at + 14 / width, y: 128, size: 19, links: [start + 2] });
                    nodes.push({ x: at - 10 / width, y: 268, size: 11, links: [] });
                    if (next > start) {
                        nodes.push({ x: at + 0.5 / stations, y: 168, size: 0, links: [start, start + 1, start + 2, next, next + 1, next + 2] });
                    }
                }
                return nodes;
            }

            function crestAt(x) {
                return surfaceAt(x) + (charted ? 0 : 13 * Math.sin(x * 0.017 + 0.8));
            }

            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop { position: 0; color: firmament.stormy ? "#2b0f20" : "#0b1233" }
                    GradientStop { position: 0.45; color: firmament.stormy ? "#33142a" : "#141b42" }
                    GradientStop { position: 1; color: "#0e1118" }
                }
            }

            Canvas {
                anchors.fill: parent
                readonly property var look: [firmament.inks, firmament.asterism, width, height]
                onLookChanged: requestPaint()
                onPaint: {
                    const context = getContext("2d");
                    context.reset();
                    const veils = Math.ceil(width / 150) + 1;
                    for (let index = 0; index < veils; index++) {
                        const ink = firmament.inks[index * 2 % firmament.inks.length];
                        const centre = Qt.point(index * 150 + 20, index % 2 ? 60 : 210);
                        const haze = context.createRadialGradient(centre.x, centre.y, 0, centre.x, centre.y, 190);
                        haze.addColorStop(0, Qt.alpha(ink, 0.26));
                        haze.addColorStop(0.5, Qt.alpha(ink, 0.09));
                        haze.addColorStop(1, Qt.alpha(ink, 0));
                        context.fillStyle = haze;
                        context.fillRect(centre.x - 190, centre.y - 190, 380, 380);
                    }
                    context.lineWidth = 1;
                    context.strokeStyle = Qt.alpha("#c9d6ff", 0.3);
                    firmament.asterism.forEach(node => node.links.forEach(link => {
                        const mate = firmament.asterism[link];
                        context.beginPath();
                        context.moveTo(node.x * width, node.y);
                        context.lineTo(mate.x * width, mate.y);
                        context.stroke();
                    }));
                }
            }

            Repeater {
                model: Math.round(firmament.width / 9)
                delegate: Rectangle {
                    required property int index
                    readonly property real seed: Math.abs(Math.sin(index * 127.1) * 43758.5) % 1
                    x: seed * 7.3 % 1 * firmament.width
                    y: seed * 13.7 % 1 * 300
                    width: index % 5 ? 1.5 : 2.5
                    height: width
                    radius: width / 2
                    color: "#ffffff"
                    opacity: 0.2 + 0.5 * Math.abs(Math.sin(firmament.beat * 0.05 + index))
                }
            }

            Canvas {
                id: silk
                readonly property int strands: 9
                readonly property var look: [firmament.beat, firmament.outline, firmament.inks]
                width: parent.width
                height: Math.min(parent.height, firmament.horizon + firmament.swing / 2 + 90)
                onLookChanged: requestPaint()

                function heightAt(x, strand) {
                    const flow = firmament.travel * 0.05;
                    const spread = strand / (strands - 1) * 2 - 1;
                    const girth = firmament.charted ? 7 : 22;
                    return firmament.crestAt(x) + (firmament.charted ? 10 : 0) + girth * spread * Math.cos(x * 0.011 - flow + spread * 0.6) + girth * 0.4 * Math.sin(x * 0.021 - flow * 1.4 + spread);
                }

                function follow(context, strand, backwards) {
                    const steps = Math.ceil(width / 8);
                    for (let step = 0; step <= steps; step++) {
                        const x = (backwards ? steps - step : step) * 8;
                        context.lineTo(x, heightAt(x, strand));
                    }
                }

                function sweep(context, strength) {
                    const paint = context.createLinearGradient(0, 0, width, 0);
                    firmament.inks.forEach((ink, index) => paint.addColorStop(index / (firmament.inks.length - 1), Qt.alpha(ink, strength)));
                    return paint;
                }

                onPaint: {
                    const context = getContext("2d");
                    context.reset();
                    if (firmament.charted) {
                        context.fillStyle = sweep(context, 0.6);
                        context.beginPath();
                        context.moveTo(0, height);
                        follow(context, 4, false);
                        context.lineTo(width, height);
                        context.closePath();
                        context.fill();
                        const dusk = context.createLinearGradient(0, firmament.horizon - firmament.swing / 2, 0, height);
                        dusk.addColorStop(0, "#00000000");
                        dusk.addColorStop(1, "#ff000000");
                        context.globalCompositeOperation = "destination-out";
                        context.fillStyle = dusk;
                        context.fillRect(0, 0, width, height);
                        context.globalCompositeOperation = "source-over";
                    }
                    const veil = sweep(context, 0.2);
                    const thread = sweep(context, 0.75);
                    context.lineWidth = 1;
                    for (let strand = 0; strand < strands; strand++) {
                        if (strand < strands - 1) {
                            context.fillStyle = veil;
                            context.beginPath();
                            context.moveTo(0, heightAt(0, strand));
                            follow(context, strand, false);
                            follow(context, strand + 1, true);
                            context.closePath();
                            context.fill();
                        }
                        context.strokeStyle = thread;
                        context.beginPath();
                        context.moveTo(0, heightAt(0, strand));
                        follow(context, strand, false);
                        context.stroke();
                    }
                }
            }

            Repeater {
                model: firmament.asterism.filter(node => node.size > 0)
                delegate: Star {
                    required property var modelData
                    required property int index
                    x: modelData.x * firmament.width - width / 2
                    y: modelData.y - width / 2
                    width: modelData.size
                    inks: ["#ffffff", firmament.asleep ? theme.ashes[2] : "#c9d6ff"]
                    opacity: 0.6 + 0.4 * Math.sin(firmament.beat * 0.08 + index * 1.7)
                }
            }

            Repeater {
                model: firmament.asleep ? 0 : 2 + firmament.stations * 2
                delegate: Item {
                    id: voyager
                    required property int index
                    readonly property real reach: firmament.width + 120
                    x: firmament.crossing(firmament.travel * (2.4 + index % 3 * 0.8) + index * reach * 0.37 + 90, 120) + 90
                    y: courseAt(x)

                    function courseAt(place) {
                        return firmament.crestAt(place) - (firmament.charted ? 0 : 10 * Math.sin(place * 0.02 + index * 2));
                    }

                    Rectangle {
                        x: -width
                        y: -1
                        width: 46
                        height: 2
                        radius: 1
                        rotation: Math.atan2(voyager.y - voyager.courseAt(voyager.x - 24), 24) * 180 / Math.PI
                        transformOrigin: Item.Right
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0; color: "#00ffffff" }
                            GradientStop { position: 1; color: "#ccffffff" }
                        }
                    }
                    Star {
                        anchors.centerIn: parent
                        width: 15 + voyager.index % 3 * 5
                        rotation: 12 * Math.sin(firmament.beat * 0.1 + voyager.index)
                        inks: ["#ffffff", "#fff3e0"]
                    }
                }
            }
        }
    }

    Override {
        slot: "machines.popup"

        MachineStage {
            radius: 26

            MachineWorld {
                id: sky
                implicitWidth: 330
                implicitHeight: 420
                readonly property var inks: asleep ? theme.ashes : lead.warning ? theme.embers : theme.spectrum

                Masthead {
                    title: sky.machine.name
                    status: sky.asleep ? Lang.tr("dead star") : sky.machine.status || Lang.tr("online")
                    dull: sky.asleep
                }

                Star {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 168 - height / 2
                    width: 210 + 76 * sky.vitals.level
                    pinch: 0.42
                    inks: sky.inks
                    scale: sky.asleep ? 0.8 : 1 + 0.03 * Math.sin(sky.beat * (0.05 + sky.vitals.agitation * 0.2))
                    rotation: sky.asleep ? 0 : 4 * Math.sin(sky.beat * 0.03)
                }
                Repeater {
                    model: sky.asleep ? 0 : 4
                    delegate: Star {
                        required property int index
                        readonly property real orbit: sky.travel * 0.045 + index * Math.PI / 2
                        x: sky.width / 2 - width / 2 + Math.cos(orbit) * 138
                        y: 168 - height / 2 + Math.sin(orbit) * 92
                        width: 16 + index % 2 * 10
                        inks: sky.inks
                        opacity: 0.85
                    }
                }
                Column {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 168 - height / 2
                    KitLabel {
                        anchors.horizontalCenter: parent.horizontalCenter
                        font.pixelSize: 40
                        font.weight: Font.Bold
                        color: "#ffffff"
                        text: sky.lead.headline.value
                    }
                    KitLabel {
                        anchors.horizontalCenter: parent.horizontalCenter
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        color: "#ffffff"
                        horizontalAlignment: Text.AlignHCenter
                        text: sky.asleep ? Lang.tr("signal off") : `${sky.lead.headline.unit} ${sky.lead.subject}\n${sky.lead.share}`.trim()
                    }
                }

                Grid {
                    anchors {
                        bottom: parent.bottom
                        horizontalCenter: parent.horizontalCenter
                        bottomMargin: 18
                    }
                    columns: Math.min(3, Math.max(1, sky.readings.length - 1))
                    rowSpacing: 14
                    columnSpacing: 4

                    Repeater {
                        model: sky.readings.slice(1)
                        delegate: Item {
                            id: satellite
                            required property var modelData
                            width: 98
                            height: 44
                            Star {
                                x: 16 - width / 2
                                y: 20 - height / 2
                                width: 12 + 22 * satellite.modelData.ratio
                                pinch: 0.3
                                inks: sky.asleep ? theme.ashes : satellite.modelData.warning ? theme.embers : theme.spectrum
                            }
                            Column {
                                x: 38
                                anchors.verticalCenter: parent.verticalCenter
                                KitLabel {
                                    font.weight: Font.DemiBold
                                    text: satellite.modelData.label
                                }
                                KitLabel {
                                    font.pixelSize: 11
                                    color: sky.tone(satellite.modelData, Style.muted)
                                    text: satellite.modelData.figures.join(" / ")
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Override {
        slot: "promethee.popup"

        Panorama {
            id: observatory
            readonly property PrometheeReport report: PrometheeReport {}
            implicitWidth: 330
            implicitHeight: charts.y + charts.implicitHeight + 14
            radius: 26
            vitals: Promethee.vitals
            module: "promethee"

            Masthead {
                title: Style.skin.words.promethee
                status: observatory.report.stateLabel
                dull: Promethee.vitals.asleep
            }
            Column {
                x: 18
                y: 50
                width: parent.width - 36
                visible: Promethee.available

                Iridescent {
                    text: observatory.report.reading.headline.value
                    inks: Promethee.paused ? theme.ashes : theme.dawn
                }
                KitLabel {
                    width: 180
                    elide: Text.ElideRight
                    font.weight: Font.DemiBold
                    text: observatory.report.reading.caption
                }
                KitLabel {
                    font.pixelSize: 12
                    color: Style.skin.skyDim
                    text: [observatory.report.since, observatory.report.context].filter(part => part).join(" · ")
                }
            }

            Column {
                id: charts
                x: 14
                y: Style.skin.clearing
                width: parent.width - 28
                spacing: Style.skin.gap

                Plate {
                    visible: Promethee.profile !== null
                    width: parent.width
                    title: `${Style.skin.words.level} ${Promethee.level.level}`
                    aside: Lang.tr("~%1 min", Promethee.level.minutesLeft)

                    Meter {
                        width: parent.width
                        ratio: Promethee.level.ratio
                    }
                    KitLabel {
                        font.pixelSize: 11
                        color: Style.skin.dim
                        text: Promethee.progress
                    }
                }
                Row {
                    id: facets
                    visible: Promethee.available
                    width: parent.width
                    spacing: Style.skin.gap

                    Repeater {
                        model: observatory.report.facts
                        delegate: Plate {
                            id: facet
                            required property var modelData
                            width: (facets.width - facets.spacing * (observatory.report.facts.length - 1)) / observatory.report.facts.length

                            KitLabel {
                                width: parent.width
                                elide: Text.ElideRight
                                font.pixelSize: 11
                                color: Style.skin.dim
                                text: facet.modelData.label
                            }
                            KitLabel {
                                width: parent.width
                                elide: Text.ElideRight
                                font.pixelSize: 14
                                font.weight: Font.Bold
                                text: facet.modelData.brief ?? facet.modelData.value
                            }
                        }
                    }
                }
                Plate {
                    visible: observatory.report.topApps.length > 0
                    width: parent.width
                    title: Style.skin.words.apps
                    aside: Promethee.hoursMinutes(Promethee.trackedSeconds)

                    Repeater {
                        model: observatory.report.topApps
                        delegate: Item {
                            id: orbiter
                            required property var modelData
                            readonly property bool live: modelData.app === (Promethee.window?.app ?? "")
                            readonly property real share: Promethee.trackedSeconds > 0 ? (modelData.seconds ?? 0) / Promethee.trackedSeconds : 0
                            width: parent.width
                            height: 24

                            Star {
                                x: 10 - width / 2
                                anchors.verticalCenter: parent.verticalCenter
                                width: 12 + 16 * Math.sqrt(orbiter.share)
                                pinch: 0.3
                                inks: orbiter.live ? theme.spectrum : ["#6f7fae", "#c9d6ff"]
                            }
                            KitLabel {
                                x: 30
                                width: 82
                                anchors.verticalCenter: parent.verticalCenter
                                elide: Text.ElideRight
                                font.weight: orbiter.live ? Font.Bold : Font.Normal
                                color: orbiter.live ? Style.skin.glow : Style.skin.ink
                                text: orbiter.modelData.app ?? ""
                            }
                            Meter {
                                x: 118
                                width: parent.width - 184
                                anchors.verticalCenter: parent.verticalCenter
                                ink: orbiter.live ? Style.skin.glow : Style.skin.dim
                                ratio: orbiter.share
                            }
                            KitLabel {
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                font.pixelSize: 12
                                text: Promethee.hoursMinutes(orbiter.modelData.seconds ?? 0)
                            }
                        }
                    }
                }
                Plate {
                    visible: observatory.report.notice !== ""
                    width: parent.width
                    hot: Promethee.available && !Promethee.authenticated

                    KitLabel {
                        width: parent.width
                        wrapMode: Text.WordWrap
                        font.pixelSize: 12
                        text: observatory.report.notice
                    }
                }
                Composer {
                    hint: observatory.report.hint
                    action: Promethee.available ? Lang.tr("Dashboard") : ""
                    dull: Promethee.vitals.asleep
                }
            }
        }
    }

    Override {
        slot: "crypto.popup"

        Panorama {
            id: almanac
            readonly property int summits: 20
            readonly property var holdings: Crypto.portfolio
            readonly property var headline: Crypto.splitPrice(Crypto.price)
            implicitWidth: 420
            implicitHeight: tables.y + tables.implicitHeight + 14
            radius: 26
            vitals: Crypto.vitals
            module: "crypto"
            relief: {
                const series = Crypto.series;
                if (series.length < 2)
                    return [Crypto.vitals.level];
                return Array.from({ length: summits }, (unused, index) => 0.05 + 0.8 * series[Math.round(index / (summits - 1) * (series.length - 1))]);
            }

            Masthead {
                title: Crypto.active?.name ?? Crypto.symbol
                status: Crypto.stale ? Lang.tr("Offline") : Style.skin.words.crypto
                starred: Crypto.active === null
                dull: Crypto.stale

                CryptoCoinIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Crypto.active !== null
                    coin: Crypto.active ?? ({})
                    size: 22
                }
            }
            Row {
                x: 18
                y: 48
                spacing: 6
                visible: !Crypto.loading

                Iridescent {
                    id: quotation
                    size: 42
                    inks: Crypto.stale ? theme.ashes : theme.dawn
                    text: almanac.headline.value
                }
                KitLabel {
                    y: quotation.height - height - 5
                    font.pixelSize: 24
                    font.weight: Font.DemiBold
                    color: Crypto.stale ? Style.skin.skyDim : theme.dawn[4]
                    text: almanac.headline.unit
                }
            }
            KitLabel {
                anchors.right: parent.right
                anchors.rightMargin: 20
                y: 58
                font.pixelSize: 24
                font.weight: Font.Bold
                color: Style.trendColor(Crypto.trend)
                text: Crypto.percent
            }

            Column {
                id: tables
                x: 14
                y: Style.skin.clearing + 8
                width: parent.width - 28
                spacing: Style.skin.gap

                Repeater {
                    model: Crypto.alerts
                    delegate: Plate {
                        id: omen
                        required property var modelData
                        width: tables.width
                        hot: true

                        KitLabel {
                            width: parent.width
                            elide: Text.ElideRight
                            font.pixelSize: 12
                            color: Style.alert
                            text: `${omen.modelData.kind === "below" ? "▼" : "▲"} ${omen.modelData.title}`
                        }
                    }
                }
                Plate {
                    visible: Crypto.coins.length > 0
                    width: parent.width
                    title: Style.skin.words.coins

                    Item {
                        width: parent.width
                        height: 1

                        CryptoCells {
                            y: -22
                            anchors.right: parent.right
                            labels: Crypto.periods
                            tones: labels.map(() => Style.skin.dim)
                        }
                    }
                    Repeater {
                        model: Crypto.coins
                        delegate: Item {
                            id: body
                            required property var modelData
                            readonly property int weight: modelData.active ? Font.Bold : Font.Normal
                            width: parent.width
                            height: 24

                            CryptoCoinIcon {
                                anchors.verticalCenter: parent.verticalCenter
                                coin: body.modelData
                                size: 20
                            }
                            KitLabel {
                                x: 30
                                anchors.verticalCenter: parent.verticalCenter
                                font.weight: body.weight
                                color: body.modelData.active ? Style.skin.glow : Style.skin.ink
                                text: body.modelData.symbol
                            }
                            CryptoSparkline {
                                x: 74
                                y: 3
                                width: 64
                                height: 18
                                series: body.modelData.series
                                stroke: Crypto.toneOf(body.modelData.change_24h, Style.skin.dim)
                            }
                            KitLabel {
                                anchors.right: shifts.left
                                anchors.verticalCenter: parent.verticalCenter
                                font.weight: body.weight
                                text: body.modelData.price
                            }
                            CryptoCells {
                                id: shifts
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                labels: [body.modelData.change_1h, body.modelData.change_24h, body.modelData.change_7d]
                                tones: labels.map(label => Crypto.toneOf(label, Style.skin.dim))
                            }
                        }
                    }
                }
                Plate {
                    visible: almanac.holdings !== null
                    width: parent.width
                    title: Style.skin.words.portfolio
                    aside: `${almanac.holdings?.change_24h ?? ""} ${almanac.holdings?.change_24h_pct ?? ""}`

                    Iridescent {
                        size: 24
                        text: almanac.holdings?.total ?? ""
                    }
                    Repeater {
                        model: almanac.holdings?.positions ?? []
                        delegate: Item {
                            id: holding
                            required property var modelData
                            width: parent.width
                            height: 18

                            KitLabel {
                                text: holding.modelData.symbol
                            }
                            Meter {
                                x: 48
                                y: 4
                                width: parent.width - 218
                                ratio: holding.modelData.share ?? 0
                                ink: holding.modelData.color
                            }
                            KitLabel {
                                anchors.right: parent.right
                                anchors.rightMargin: 78
                                font.pixelSize: 12
                                color: Style.skin.dim
                                text: holding.modelData.quantity
                            }
                            KitLabel {
                                anchors.right: parent.right
                                font.pixelSize: 12
                                text: holding.modelData.value
                            }
                        }
                    }
                }
                Composer {
                    hint: Lang.tr("Wheel: next")
                    action: Lang.tr("Right click: chart")
                    dull: Crypto.stale
                }
            }
        }
    }

    Override {
        slot: "promethee.mark"

        BarMark {
            antialiasing: true
            smooth: true
            onDrawn: context => {
                const beat = lit ? 1 + 0.1 * Math.sin(time * 0.22) : 0.82;
                const star = (x, y, reach, ink) => {
                    const waist = reach * 0.16;
                    context.fillStyle = ink;
                    context.beginPath();
                    context.moveTo(x, y - reach);
                    context.quadraticCurveTo(x + waist, y - waist, x + reach, y);
                    context.quadraticCurveTo(x + waist, y + waist, x, y + reach);
                    context.quadraticCurveTo(x - waist, y + waist, x - reach, y);
                    context.quadraticCurveTo(x - waist, y - waist, x, y - reach);
                    context.fill();
                };
                const sheen = context.createLinearGradient(6, 34, 38, 2);
                theme.dawn.forEach((ink, index) => sheen.addColorStop(index / 4, ink));
                star(20, 19, 16 * beat, sheen);
                star(37, 7, 5 + (lit ? 2 * Math.sin(time * 0.3) : 0), theme.dawn[3]);
                star(37, 31, 3.5 + (lit ? 1.5 * Math.sin(time * 0.3 + 2) : 0), theme.dawn[0]);
            }
        }
    }

    Override {
        slot: "crypto.mark"

        BarMark {
            antialiasing: true
            smooth: true
            onDrawn: context => {
                const sheen = context.createLinearGradient(8, 32, 36, 4);
                theme.spectrum.forEach((ink, index) => sheen.addColorStop(index / 4, ink));
                context.fillStyle = sheen;
                context.beginPath();
                context.arc(22, 18, 17, 0, Math.PI * 2);
                context.fill();
                context.strokeStyle = Qt.alpha("#ffffff", 0.75);
                context.lineWidth = 2;
                context.beginPath();
                context.arc(22, 18, 14, time * 0.09, time * 0.09 + 1.6);
                context.stroke();
                engrave(context, "#ffffff");
            }
        }
    }

    Override {
        slot: "bar.world"

        BarWorld {
            antialiasing: true
            smooth: true
            interval: 90

            function sparkle(context, x, y, radius, strength, turn) {
                const paint = context.createLinearGradient(x - radius, y + radius, x + radius, y - radius);
                spectrum.forEach((ink, index) => paint.addColorStop(index / (spectrum.length - 1), Qt.alpha(ink, strength)));
                context.save();
                context.fillStyle = paint;
                context.translate(x, y);
                context.rotate(turn);
                context.beginPath();
                context.moveTo(0, -radius);
                for (let point = 1; point <= 4; point++) {
                    const angle = point * Math.PI / 2 - Math.PI / 2;
                    context.quadraticCurveTo(0, 0, Math.cos(angle) * radius, Math.sin(angle) * radius);
                }
                context.fill();
                context.restore();
            }

            onDrawn: context => {
                for (let index = 0; index < 16; index++) {
                    const mote = drop(index, 0.4);
                    const pulse = 0.5 + 0.5 * Math.sin(time * 0.09 + index * 1.7);
                    sparkle(context, mote.x * 2, height - mote.y * 2, 3 + mote.grain * 5 * pulse, 0.35 + pulse * 0.5, 0);
                }
                [upper, lower].forEach((view, index) => {
                    const breath = Math.sin(time * 0.05 + index * 2.4);
                    const y = view.middle * 2;
                    sparkle(context, 32, y, 25 + 4 * breath, 1, index * 0.2 + breath * 0.12);
                    sparkle(context, 51, y - 34, 8 - 3 * breath, 0.9, 0);
                    sparkle(context, 13, y + 36, 6 + 3 * breath, 0.9, 0);
                });
            }
        }
    }

    scene: PixelScene {
        property real pulsed: 0
        readonly property var spectrum: theme.spectrum

        function paintSparkle(context, centreX, centreY, radius) {
            const span = Math.ceil(radius);
            for (let y = -span; y <= span; y++) {
                for (let x = -span; x <= span; x++) {
                    if (Math.sqrt(Math.abs(x)) + Math.sqrt(Math.abs(y)) > Math.sqrt(radius) + 0.08)
                        continue;
                    const progress = (x + y + span * 1.2) / (span * 2.4) * (spectrum.length - 1) + 0.6 * Math.sin(pulsed * 0.5);
                    const step = Math.floor(progress + dither(x + 32, y + 32));
                    const ink = spectrum[Math.max(0, Math.min(spectrum.length - 1, step))];
                    paintPixels(context, Math.round(centreX) + x, Math.round(centreY) + y, 1, stormy ? tint : faded(ink));
                }
            }
        }

        onAdvanced: pulsed += asleep ? 0 : 0.06 + agitation * 0.4
        onDrawn: context => {
            paintStars(context, 16, 4);
            const count = asleep ? 2 : 3 + Math.round(level * 11);
            for (let index = 0; index < count; index++) {
                const size = 1.5 + 2.8 * Math.abs(Math.sin(pulsed + index * 1.9));
                const x = 4 + scatter(index + 2) * (columns - 8);
                const y = 3 + scatter(index + 33) * (rows - 6);
                if (Math.abs(x - 45) > 16)
                    paintSparkle(context, x, y, size);
            }
            const orbit = pulsed * 0.7;
            const spread = asleep ? 0 : 9;
            paintSparkle(context, 45 + Math.cos(orbit) * spread, 12.5 + Math.sin(orbit) * 2, 10 + Math.sin(pulsed) * 1.5);
            paintSparkle(context, 45 - Math.cos(orbit) * spread, 12.5 - Math.sin(orbit) * 2, asleep ? 6 : 7 - Math.sin(pulsed) * 1.5);
            if (asleep)
                paintSnore(context, 56, 5);
        }
    }

    Override {
        slot: "overview.realm"

        Orbit {
            id: constellation
            tracers: theme.spectrum
            heart: Component {
                Globe {
                    girth: 56 * constellation.unit
                    lift: constellation.eye
                    twin: 1
                    night: "#0b0e16"
                    haze: "#5a5fd0"
                    sea: "#4f8dff"
                    land: "#e8857f"
                    light: "#eef2ff"
                }
            }
        }
    }
}
