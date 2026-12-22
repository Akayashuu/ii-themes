import QtQuick
import QtQuick.Layouts
import qs.modules.kit.core

KitPanel {
    id: root
    readonly property PrometheeReport report: PrometheeReport {}

    implicitWidth: 300
    implicitHeight: content.implicitHeight

    ColumnLayout {
        id: content
        anchors.fill: parent
        spacing: 0

        ColumnLayout {
            Layout.fillWidth: true
            Layout.margins: 14
            Layout.bottomMargin: 12
            spacing: 12

            KitPill {
                PrometheeMark {
                    color: Promethee.running ? Style.accent : Style.muted
                }
                KitLabel {
                    font.weight: Font.Medium
                    color: Promethee.running ? Style.text : Style.muted
                    text: root.report.stateLabel
                }
            }

            KitScene {
                module: "promethee"
                vitals: Promethee.vitals
            }

            ColumnLayout {
                Layout.fillWidth: true
                visible: Promethee.available
                spacing: 3

                KitHero {
                    Layout.fillWidth: true
                    reading: root.report.reading
                }

                RowLayout {
                    spacing: 6

                    KitIcon {
                        iconSize: 13
                        color: Style.accent
                        name: "schedule"
                    }
                    KitLabel {
                        font.pixelSize: 12
                        color: Style.accent
                        text: root.report.since
                    }
                    Rectangle {
                        visible: root.report.context !== ""
                        implicitWidth: 3
                        implicitHeight: 3
                        radius: Style.pixelated ? 0 : 1.5
                        color: Style.faint
                    }
                    KitLabel {
                        font.pixelSize: 12
                        color: Style.muted
                        text: root.report.context
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                visible: Promethee.profile !== null
                spacing: 6

                KitLabel {
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    font.letterSpacing: 0.6
                    color: Style.accent
                    text: "NIVEAU %1".arg(Promethee.level.level)
                }
                GaugeBar {
                    Layout.fillWidth: true
                    ratio: Promethee.level.ratio
                    fillColor: Style.accent
                }
                RowLayout {
                    Layout.fillWidth: true

                    KitLabel {
                        Layout.fillWidth: true
                        font.pixelSize: 11
                        color: Style.faint
                        text: `${Promethee.grouped(Promethee.level.into)} / ${Promethee.grouped(Promethee.level.span)} XP`
                    }
                    KitLabel {
                        font.pixelSize: 11
                        color: Style.faint
                        text: "~%1 MIN".arg(Promethee.level.minutesLeft)
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                visible: Promethee.available
                spacing: 9

                Repeater {
                    model: root.report.facts
                    delegate: KitFact {
                        required property var modelData
                        Layout.fillWidth: true
                        icon: modelData.icon
                        label: modelData.label
                        value: modelData.value
                    }
                }
            }

            PrometheeApps {
                Layout.fillWidth: true
                visible: root.report.topApps.length > 0
                apps: root.report.topApps
            }

            KitLabel {
                Layout.fillWidth: true
                visible: root.report.notice !== ""
                wrapMode: Text.WordWrap
                font.pixelSize: 12
                color: Promethee.available && !Promethee.authenticated ? Style.alert : Style.muted
                text: root.report.notice
            }
        }

        KitFooter {
            Layout.fillWidth: true
            hint: root.report.hint
            aside: Promethee.available ? "Tableau →" : ""
        }
    }
}
