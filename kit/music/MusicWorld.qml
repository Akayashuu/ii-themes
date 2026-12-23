import QtQuick
import qs.modules.kit.core

Panorama {
    id: root
    readonly property var skin: Style.skin

    implicitWidth: 420
    implicitHeight: plates.y + plates.implicitHeight + 12
    vitals: Music.vitals
    relief: Music.relief
    module: "music"

    MusicMarquee {
        width: parent.width
        track: Music.track
    }

    Column {
        id: plates
        x: 12
        y: root.skin.clearing + 14
        width: parent.width - 24
        spacing: root.skin.gap

        Plate {
            visible: Music.available
            width: parent.width
            place: 1
            title: Music.timed ? Music.elapsed : Lang.tr("Live")
            aside: Music.timed ? Music.total : ""

            Meter {
                visible: Music.timed
                width: parent.width
                ratio: Music.ratio
            }
        }

        Row {
            id: tiles
            visible: Music.facts.length > 0
            width: parent.width
            spacing: root.skin.gap

            Repeater {
                model: Music.facts
                delegate: Plate {
                    id: tile
                    required property var modelData
                    required property int index
                    width: (tiles.width - tiles.spacing * (Music.facts.length - 1)) / Music.facts.length
                    place: index + 2

                    KitLabel {
                        font.pixelSize: 11
                        color: root.skin.dim
                        text: tile.modelData.label
                    }
                    KitLabel {
                        width: parent.width
                        elide: Text.ElideRight
                        font.weight: Font.Bold
                        color: root.skin.ink
                        text: tile.modelData.value
                    }
                }
            }
        }

        Plate {
            width: parent.width
            place: 5

            Item {
                width: parent.width
                height: 15

                KitLabel {
                    font.pixelSize: 11
                    color: root.skin.dim
                    text: Music.hint
                }
                KitLabel {
                    anchors.right: parent.right
                    font.pixelSize: 11
                    color: root.skin.glow
                    text: Lang.tr("Right: next →")
                }
            }
        }
    }
}
