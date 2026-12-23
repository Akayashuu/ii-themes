import QtQuick
import qs.modules.common
import qs.modules.kit.core
import qs.modules.kit.promethee
import qs.modules.kit.themes.claude

Dress {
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
                    frames: Promethee.running ? Style.theme.critterFrames.slice(0, 2) : Style.theme.critterFrames.slice(2)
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
                    poses: focus.resting ? Style.theme.critterFrames.slice(2) : Style.theme.critterFrames.slice(0, 2)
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
}
