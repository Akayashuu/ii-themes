import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.modules.kit.core

KitPanel {
    id: root
    implicitWidth: 300
    implicitHeight: content.implicitHeight + 28

    ColumnLayout {
        id: content
        anchors.fill: parent
        anchors.margins: 14
        spacing: 12

        KitPill {
            KitIcon {
                name: "calendar_month"
                color: Style.accent
            }
            KitLabel {
                font.weight: Font.Medium
                text: `${Clock.weekday} ${Clock.dayMonth}`
            }
        }

        KitScene {
            module: "clock"
            vitals: Clock.vitals
        }

        KitHero {
            Layout.fillWidth: true
            reading: ({
                headline: { value: Clock.time, unit: Clock.seconds },
                caption: Lang.tr("Day %1 of the year", Clock.dayOfYear),
                ratio: Clock.dayRatio,
                warning: false,
                dimmed: false
            })
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 9

            Repeater {
                model: Clock.facts
                delegate: KitFact {
                    required property var modelData
                    Layout.fillWidth: true
                    icon: modelData.icon
                    label: modelData.label
                    value: modelData.value
                }
            }
        }

        KitBox {
            Layout.fillWidth: true
            spacing: 8

            KitLabel {
                caps: true
                text: Clock.month
            }
            ClockCalendar {
                Layout.fillWidth: true
                ink: Style.text
                dim: Style.muted
                glow: Style.accent
                curve: Style.pixelated ? 0 : 6
            }
        }

        KitBox {
            Layout.fillWidth: true
            spacing: 6

            KitLabel {
                caps: true
                text: Lang.tr("To do")
            }
            Repeater {
                model: Clock.tasks.length > 0 ? Clock.tasks.slice(0, 5) : [Lang.tr("Nothing pending")]
                delegate: KitLabel {
                    required property string modelData
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    color: Clock.tasks.length > 0 ? Style.text : Style.muted
                    text: modelData
                }
            }
        }

        Repeater {
            model: ScriptModel {
                values: Plugs.into("clock")
            }
            delegate: KitBox {
                id: block
                required property string modelData
                Layout.fillWidth: true
                visible: plug.filled
                spacing: 6

                KitLabel {
                    caps: true
                    text: Modules.titleOf(block.modelData)
                }
                Plug {
                    id: plug
                    Layout.fillWidth: true
                    module: block.modelData
                    outlet: "clock"
                }
            }
        }
    }
}
