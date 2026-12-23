import QtQuick
import qs.modules.kit.core

Panorama {
    id: root
    readonly property var skin: Style.skin

    implicitWidth: 330
    implicitHeight: plates.y + plates.implicitHeight + 12
    vitals: Clock.vitals
    relief: Clock.daylight
    module: "clock"

    PixelText {
        x: 15
        y: 15
        text: root.skin.word("clock", Clock.weekday)
        color: root.skin.sky
        shade: root.skin.skyShade
    }
    PixelText {
        anchors.right: parent.right
        anchors.rightMargin: 15
        y: 15
        text: Clock.dayMonth
        color: root.skin.sky
        shade: root.skin.skyShade
    }

    PixelText {
        id: hours
        x: 15
        y: 44
        pixelSize: 6
        text: Clock.time
        color: root.skin.sky
        shade: root.skin.skyShade
    }
    PixelText {
        x: hours.x + hours.width + 9
        y: 68
        pixelSize: 3
        text: Clock.seconds
        color: root.skin.skyDim
        shade: root.skin.skyShade
    }
    KitLabel {
        x: 15
        y: 106
        font.weight: Font.DemiBold
        color: root.skin.sky
        style: Text.Raised
        styleColor: root.skin.skyShade
        text: Lang.tr("Day %1, week %2", Clock.dayOfYear, Clock.week)
    }

    Column {
        id: plates
        x: 12
        y: root.skin.clearing
        width: parent.width - 24
        spacing: root.skin.gap

        Plate {
            width: parent.width
            place: 1
            title: root.skin.word("day", Lang.tr("Day"))
            aside: Lang.percent(Math.round(Clock.dayRatio * 100))

            Meter {
                width: parent.width
                ratio: Clock.dayRatio
            }
        }

        Row {
            id: tiles
            readonly property var facts: Clock.facts.slice(1)
            width: parent.width
            spacing: root.skin.gap

            Repeater {
                model: tiles.facts
                delegate: Plate {
                    id: tile
                    required property var modelData
                    required property int index
                    width: (tiles.width - tiles.spacing) / 2
                    place: index + 2

                    Item {
                        width: parent.width
                        height: 17

                        KitLabel {
                            anchors.verticalCenter: parent.verticalCenter
                            font.pixelSize: 11
                            color: root.skin.dim
                            text: tile.modelData.label
                        }
                        MoonPhase {
                            id: phase
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            visible: tile.index === 0
                        }
                        KitLabel {
                            anchors.right: phase.visible ? phase.left : parent.right
                            anchors.rightMargin: phase.visible ? 7 : 0
                            anchors.verticalCenter: parent.verticalCenter
                            font.weight: Font.Bold
                            color: root.skin.ink
                            text: tile.modelData.value
                        }
                    }
                }
            }
        }

        Plate {
            width: parent.width
            place: 4
            title: root.skin.word("calendar", Clock.month)

            ClockCalendar {
                width: parent.width
                curve: root.skin.radius / 2
            }
        }

        Plate {
            width: parent.width
            place: 5
            title: root.skin.word("tasks", Lang.tr("To do"))
            aside: Clock.tasks.length > 0 ? `${Clock.tasks.length}` : ""

            Repeater {
                model: Clock.tasks.length > 0 ? Clock.tasks.slice(0, 5) : [Lang.tr("Nothing pending")]
                delegate: Item {
                    id: task
                    required property string modelData
                    width: parent?.width ?? 0
                    height: 16

                    Rectangle {
                        y: 5
                        visible: Clock.tasks.length > 0
                        width: 6
                        height: 6
                        color: root.skin.glow
                    }
                    KitLabel {
                        x: Clock.tasks.length > 0 ? 14 : 0
                        width: parent.width - x
                        elide: Text.ElideRight
                        font.pixelSize: 12
                        color: Clock.tasks.length > 0 ? root.skin.ink : root.skin.dim
                        text: task.modelData
                    }
                }
            }
        }

        ClockPlugs {
            width: parent.width
            visible: implicitHeight > 0
            place: 6
        }
    }
}
