import QtQuick
import qs.modules.kit.core
import qs.modules.kit.promethee
import qs.modules.kit.themes.tux

Dress {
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
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                const frame = Style.theme.penguinFrames[lit ? Math.floor(time / 5) % Style.theme.penguinFrames.length : 0];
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
}
