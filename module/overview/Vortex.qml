import QtQuick
import qs.modules.kit.core

Item {
    id: root
    property real girth: 36
    property real pallor: 0
    property real lift: 0.4
    property int grain: 4
    property real beat: 0

    BlackHole {
        width: Math.ceil(root.width / root.grain)
        height: Math.ceil(root.height / root.grain)
        scale: root.grain
        transformOrigin: Item.TopLeft
        layer.enabled: true
        layer.smooth: false
        grain: 1
        girth: root.girth
        centre: Qt.vector2d(Math.round(width / 2), Math.round(height * root.lift))
        phase: root.beat * 0.16
        beat: root.beat
        heat: 0.6
        pallor: root.pallor
    }

    Timer {
        running: root.visible && Style.animated
        repeat: true
        interval: 90
        onTriggered: root.beat++
    }
}
