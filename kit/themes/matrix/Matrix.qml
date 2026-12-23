import QtQuick
import qs.modules.common
import qs.modules.kit.core
import qs.modules.kit.machines
import qs.modules.kit.overview
import qs.services

Theme {
    id: theme
    card: "#060b07"
    accent: "#3ddc6a"
    text: "#d3f5da"
    focalHeight: 120
    bar: BarLayout {
        form: "horizon"
    }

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
    prompt: TerminalPrompt {
        edge: "brackets"
        glyph: ">"
        trouble: "!"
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
            readonly property int lane: 9
            readonly property int line: 11
            horizon: 152
            swing: 90

            function floorAt(place) {
                return Math.round(surfaceAt((place + 0.5) * lane) / line);
            }

            Glyphs {
                anchors.fill: parent
                alphabet: theme.alphabet
                cellWidth: construct.lane
                cellHeight: construct.line
                time: rain.time

                PixelScene {
                    id: rain
                    readonly property bool charted: construct.module === "crypto"
                    readonly property int veiled: construct.module === "machines" ? 3 : 9
                    readonly property var shades: [0.9, 0.7, 0.52, 0.38, 0.27, 0.18, 0.12].map(strength => blend(Style.card, tint, strength))
                    anchors.fill: parent
                    pixelSize: 1
                    interval: 110
                    vitals: construct.vitals

                    function paintLane(context, lane, floor) {
                        const wealth = Math.max(0, Math.min(1, construct.levelAt(lane * construct.lane)));
                        if (scatter(lane + 5) > 0.6 + wealth * 0.4)
                            return;
                        const trail = 6 + Math.round(wealth * 12);
                        const loop = rows + trail + Math.floor(scatter(lane + 90) * 9);
                        const fallen = asleep ? 0 : construct.travel * (0.35 + scatter(lane + 40) * 0.5);
                        const head = Math.floor(wrap(fallen + scatter(lane) * loop, loop));
                        for (let step = 0; step < trail; step++) {
                            const line = head - step;
                            const shade = Math.floor(step / trail * shades.length);
                            if (line >= 0 && line < floor)
                                paintPixels(context, lane, line, 1, line < veiled ? shades[Math.min(shades.length - 1, shade + 4)] : step === 0 ? Style.text : shades[shade]);
                        }
                    }

                    onDrawn: context => {
                        for (let lane = 0; lane < columns; lane++) {
                            const floor = charted ? construct.floorAt(lane) : rows;
                            paintLane(context, lane, floor);
                            for (let line = floor; line < rows; line++)
                                paintPixels(context, lane, line, 1, shades[Math.min(shades.length - 1, line - floor)]);
                        }
                    }
                }
            }

            PixelScene {
                anchors.fill: parent
                visible: rain.charted
                pixelSize: 1
                still: true
                vitals: construct.vitals
                cue: construct.outline
                onDrawn: context => {
                    for (let lane = 0; lane < rain.columns; lane++)
                        paintBlock(context, lane * construct.lane, construct.floorAt(lane) * construct.line - 3, construct.lane, 3, "#eafff0");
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
