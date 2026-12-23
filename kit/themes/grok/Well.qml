import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property var vitals
    required property real pallor
    clip: true

    PixelScene {
        anchors.fill: parent
        interval: 400
        vitals: root.vitals
        onDrawn: context => paintStars(context, 40, 11)
    }
    BlackHole {
        anchors.fill: parent
        grain: 2
        girth: 4 + 23 * root.vitals.level
        lean: 0.12
        phase: orbiting.phase
        heat: root.vitals.level
        ember: root.vitals.stormy ? 1 : 0
        pallor: root.pallor
    }
    FrameAnimation {
        id: orbiting
        property real phase: 0
        running: root.visible && Style.animated
        onTriggered: phase = (phase + frameTime * (0.4 + root.vitals.agitation * 2.2)) % 50000
    }
}
