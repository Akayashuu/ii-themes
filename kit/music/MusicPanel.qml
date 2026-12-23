import QtQuick
import QtQuick.Layouts
import qs.modules.kit.core

KitPanel {
    id: root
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
                KitIcon {
                    name: Music.playing ? "graphic_eq" : "music_note"
                    color: Music.playing ? Style.accent : Style.muted
                }
                KitLabel {
                    font.weight: Font.Medium
                    color: Music.playing ? Style.text : Style.muted
                    text: Music.stateLabel
                }
            }

            KitScene {
                module: "music"
                vitals: Music.vitals
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                MusicCover {
                    implicitWidth: 64
                    implicitHeight: 64
                    radius: Style.pixelated ? 0 : 10
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 3

                    KitLabel {
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                        text: Music.available ? Music.title : Lang.tr("Nothing playing")
                    }
                    KitLabel {
                        Layout.fillWidth: true
                        visible: text !== ""
                        elide: Text.ElideRight
                        color: Style.muted
                        text: Music.artist
                    }
                }
            }

            Row {
                id: spectrum
                Layout.fillWidth: true
                Layout.preferredHeight: 36
                visible: Music.available
                spacing: 3

                Repeater {
                    model: 24
                    delegate: Rectangle {
                        required property int index
                        y: 36 - height
                        width: (spectrum.width - spectrum.spacing * 23) / 24
                        height: Math.max(2, 36 * (Music.relief[index] ?? 0))
                        radius: Style.pixelated ? 0 : 1.5
                        color: Music.playing ? Style.accent : Style.track
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                visible: Music.timed
                spacing: 6

                GaugeBar {
                    Layout.fillWidth: true
                    ratio: Music.ratio
                    fillColor: Style.accent
                }
                RowLayout {
                    KitLabel {
                        Layout.fillWidth: true
                        font.pixelSize: 11
                        color: Style.faint
                        text: Music.elapsed
                    }
                    KitLabel {
                        font.pixelSize: 11
                        color: Style.faint
                        text: Music.total
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                visible: Music.facts.length > 0
                spacing: 9

                Repeater {
                    model: Music.facts
                    delegate: KitFact {
                        required property var modelData
                        Layout.fillWidth: true
                        icon: modelData.icon
                        label: modelData.label
                        value: modelData.value
                    }
                }
            }
        }

        KitFooter {
            Layout.fillWidth: true
            hint: Music.hint
        }
    }
}
