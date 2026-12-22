import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.modules.common
import qs.modules.kit.core
import qs.services

Panorama {
    id: root
    readonly property PrometheeReport report: PrometheeReport {}
    readonly property var skin: Style.skin

    implicitWidth: 330
    implicitHeight: plates.y + plates.implicitHeight + 12
    vitals: Promethee.vitals
    module: "promethee"

    PixelText {
        x: 15
        y: 15
        text: root.skin.word("promethee", "Promethee")
        color: root.skin.sky
        shade: root.skin.skyShade
    }
    PixelText {
        anchors.right: parent.right
        anchors.rightMargin: 15
        y: 15
        text: root.report.stateLabel
        color: Promethee.running ? root.skin.sky : root.skin.skyDim
        shade: root.skin.skyShade
    }

    Column {
        x: 15
        y: 44
        width: parent.width - 30
        spacing: 7
        visible: Promethee.available

        PixelText {
            pixelSize: text.length > 6 ? 4 : 5
            text: root.report.reading.headline.value
            color: Promethee.paused ? root.skin.skyDim : root.skin.sky
            shade: root.skin.skyShade
        }
        KitLabel {
            width: parent.width
            elide: Text.ElideRight
            font.weight: Font.DemiBold
            color: root.skin.sky
            style: Text.Raised
            styleColor: root.skin.skyShade
            text: root.report.reading.caption
        }
        KitLabel {
            font.pixelSize: 12
            color: root.skin.skyDim
            style: Text.Raised
            styleColor: root.skin.skyShade
            text: [root.report.since, root.report.context].filter(part => part).join(" · ")
        }
    }

    Column {
        id: plates
        x: 12
        y: root.skin.clearing
        width: parent.width - 24
        spacing: root.skin.gap

        Plate {
            visible: Promethee.profile !== null
            width: parent.width
            place: 0
            title: `${root.skin.word("level", "Niveau")} ${Promethee.level.level}`
            aside: "~%1 MIN".arg(Promethee.level.minutesLeft)

            Meter {
                width: parent.width
                ratio: Promethee.level.ratio
            }
            KitLabel {
                font.pixelSize: 11
                color: root.skin.dim
                text: `${Promethee.grouped(Promethee.level.into)} / ${Promethee.grouped(Promethee.level.span)} XP`
            }
        }

        Row {
            id: tiles
            visible: Promethee.available
            width: parent.width
            spacing: root.skin.gap

            Repeater {
                model: root.report.facts
                delegate: Plate {
                    id: tile
                    required property var modelData
                    required property int index
                    width: (tiles.width - tiles.spacing * (root.report.facts.length - 1)) / root.report.facts.length
                    place: index + 1

                    KitLabel {
                        width: parent.width
                        elide: Text.ElideRight
                        font.pixelSize: 11
                        color: root.skin.dim
                        text: tile.modelData.label
                    }
                    KitLabel {
                        width: parent.width
                        elide: Text.ElideRight
                        font.weight: Font.Bold
                        color: root.skin.ink
                        text: tile.modelData.brief ?? tile.modelData.value
                    }
                }
            }
        }

        Plate {
            visible: root.report.topApps.length > 0
            width: parent.width
            place: 4
            title: root.skin.word("apps", "Applis du jour")
            aside: Promethee.hoursMinutes(Promethee.trackedSeconds)

            Repeater {
                model: root.report.topApps
                delegate: Item {
                    id: row
                    required property var modelData
                    readonly property bool live: modelData.app === (Promethee.window?.app ?? "")
                    readonly property string iconSource: Quickshell.iconPath(AppSearch.guessIcon(modelData.app ?? ""), true)
                    width: parent?.width ?? 0
                    height: 22

                    IconImage {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: row.iconSource !== ""
                        source: row.iconSource
                        implicitSize: 20
                    }
                    PixelText {
                        x: 4
                        y: 3
                        visible: row.iconSource === ""
                        color: root.skin.glow
                        text: (row.modelData.app ?? "?").slice(0, 1).toUpperCase()
                    }
                    KitLabel {
                        x: 28
                        width: parent.width * 0.4 - 28
                        anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        font.weight: row.live ? Font.Bold : Font.Normal
                        color: row.live ? root.skin.glow : root.skin.ink
                        text: row.modelData.app ?? ""
                    }
                    Meter {
                        x: parent.width * 0.4 + 8
                        width: parent.width * 0.6 - 74
                        anchors.verticalCenter: parent.verticalCenter
                        ink: row.live ? root.skin.glow : root.skin.dim
                        ratio: Promethee.trackedSeconds > 0 ? (row.modelData.seconds ?? 0) / Promethee.trackedSeconds : 0
                    }
                    KitLabel {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        font.pixelSize: 12
                        color: root.skin.ink
                        text: Promethee.hoursMinutes(row.modelData.seconds ?? 0)
                    }
                }
            }
        }

        Plate {
            width: parent.width
            place: 5
            hot: Promethee.available && !Promethee.authenticated

            KitLabel {
                width: parent.width
                visible: root.report.notice !== ""
                wrapMode: Text.WordWrap
                font.pixelSize: 12
                color: root.skin.ink
                text: root.report.notice
            }
            Item {
                width: parent.width
                height: 15

                KitLabel {
                    font.pixelSize: 11
                    color: root.skin.dim
                    text: root.report.hint
                }
                KitLabel {
                    anchors.right: parent.right
                    visible: Promethee.available
                    font.pixelSize: 11
                    color: root.skin.glow
                    text: "Tableau →"
                }
            }
        }
    }
}
