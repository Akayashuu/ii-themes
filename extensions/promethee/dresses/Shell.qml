import QtQuick
import Quickshell
import qs.modules.common
import qs.modules.kit.core
import qs.modules.kit.promethee
import qs.modules.kit.themes.shell
import qs.services

Dress {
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
                    hue: Style.theme.hues[0]
                }
                Ring {
                    anchors.fill: parent
                    place: 1
                    ratio: session.report.focusShare / 100
                    hue: Style.theme.hues[1]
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
                            dot: Style.theme.hues[index % 3]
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
}
