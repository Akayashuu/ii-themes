import QtQuick
import qs.modules.kit.core

Column {
    id: root
    property color ink: Style.skin.ink
    property color dim: Style.skin.dim
    property color glow: Style.skin.glow
    property color face: [Style.card, Style.skin.plate, ink].reduce((best, tone) => distance(tone) > distance(best) ? tone : best)
    property real curve: 0
    property int rowHeight: 18
    readonly property real cell: width / 7
    spacing: 2

    function brightness(tone) {
        return 0.3 * tone.r + 0.59 * tone.g + 0.11 * tone.b;
    }

    function distance(tone) {
        return Math.abs(brightness(tone) - brightness(glow));
    }

    Row {
        Repeater {
            model: ["L", "M", "M", "J", "V", "S", "D"]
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
        model: Clock.weeks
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
