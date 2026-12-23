import QtQuick
import qs.modules.kit.core
import qs.modules.kit.promethee
import qs.modules.kit.themes.matrix

Dress {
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
}
