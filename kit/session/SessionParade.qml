import QtQuick
import qs.modules.kit.core
import qs.modules.kit.wallpaper

Item {
    id: root
    required property var departure
    required property var vitals
    readonly property int side: Math.round(Math.min(height * 0.13, width / 11))
    readonly property int stride: Math.round(side * 1.2)
    readonly property real shore: Math.round(height * 0.56)

    Vista {
        anchors.fill: parent
        vitals: root.vitals
    }

    Repeater {
        model: root.departure.choices.length
        delegate: SessionTile {
            id: tile
            required property int index
            readonly property bool falling: root.departure.leaving && !chosen
            departure: root.departure
            place: index
            width: root.side
            height: root.side
            x: Math.round((root.width - root.stride * root.departure.choices.length + root.stride - root.side) / 2 + index * root.stride)
            y: falling ? root.height + root.side : root.shore - height - (lit ? root.side * 0.22 : 0)
            scale: chosen && root.departure.leaving ? 1.35 : 1

            Behavior on y {
                enabled: Style.animated
                NumberAnimation {
                    duration: tile.falling ? 380 + 70 * tile.index : 180
                    easing.type: tile.falling ? Easing.InBack : Easing.OutBack
                }
            }
            Behavior on scale {
                enabled: Style.animated
                NumberAnimation {
                    duration: 300
                    easing.type: Easing.OutBack
                }
            }
        }
    }
}
