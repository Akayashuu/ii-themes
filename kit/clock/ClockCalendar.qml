import QtQuick
import qs.modules.kit.core

Column {
    id: root
    property color ink: Style.skin.ink
    property color dim: Style.skin.dim
    property color glow: Style.skin.glow
    property color face: Style.skin.facing(glow, ink)
    property var weeks: Clock.weeks
    property real curve: 0
    property int rowHeight: 18
    readonly property real cell: width / 7
    spacing: 2

    Row {
        Repeater {
            model: Array.from({ length: 7 }, (unused, rank) => Lang.locale.dayName((rank + 1) % 7, Locale.NarrowFormat))
            delegate: KitLabel {
                required property string modelData
                width: root.cell
                horizontalAlignment: Text.AlignHCenter
                font.pixelSize: 11
                color: root.dim
                text: modelData
            }
        }
    }

    Repeater {
        model: root.weeks
        delegate: Row {
            id: week
            required property var modelData

            Repeater {
                model: week.modelData
                delegate: Item {
                    id: day
                    required property var modelData
                    width: root.cell
                    height: root.rowHeight

                    Rectangle {
                        anchors.centerIn: parent
                        visible: day.modelData.current
                        width: 26
                        height: root.rowHeight
                        radius: root.curve
                        color: root.glow
                    }
                    KitLabel {
                        anchors.centerIn: parent
                        font.pixelSize: 12
                        font.weight: day.modelData.current ? Font.Bold : Font.Normal
                        color: day.modelData.current ? root.face : day.modelData.weekend ? root.dim : root.ink
                        opacity: day.modelData.inside ? 1 : 0.35
                        text: day.modelData.day
                    }
                }
            }
        }
    }
}
