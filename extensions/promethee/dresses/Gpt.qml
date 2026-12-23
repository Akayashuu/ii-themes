import QtQuick
import qs.modules.kit.core
import qs.modules.kit.promethee
import qs.modules.kit.themes.gpt

Dress {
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
}
