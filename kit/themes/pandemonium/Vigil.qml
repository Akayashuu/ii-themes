import QtQuick
import qs.modules.kit.core

World {
    id: root
    required property var blaze
    property bool possessed: false
    readonly property int grain: Math.max(3, Math.round(height / 270))
    readonly property real shore: height * 0.76
    readonly property real throne: width * 0.74

    relief: [0.7, 0.55, 0.35, 0.3, 0.25, 0.2, 0.3, 0.4, 0.55, 0.8]
    horizon: height * 0.95
    swing: height * 0.1

    Inferno {
        anchors.fill: parent
        blaze: root.blaze
        grain: root.grain
        beat: root.beat
        travel: root.beat * (0.4 + root.vitals.agitation)
        shore: root.shore
        hearth: root.throne
        heat: root.asleep ? 0.1 : 0.3 + root.vitals.level * 0.7
    }
    Idol {
        width: parent.width
        height: root.shore
        blaze: root.blaze
        grain: root.grain
        beat: root.beat
        girth: root.height * 0.24
        centre: Qt.point(root.throne, root.height * (root.asleep ? 0.53 : 0.5))
        gaze: root.asleep ? Qt.point(0, 0.9) : Qt.point(-0.75, 0.1)
        possessed: root.possessed
        waking: root.asleep ? 0 : 1
        fury: root.stormy ? 1 : root.vitals.level
        roar: root.stormy ? 1 : root.vitals.agitation
    }
    Citadel {
        anchors.fill: parent
        grain: root.grain
        blaze: root.blaze
        shore: root.shore
        throne: root.throne
        stature: root.height * 0.34
        clearance: root.width * 0.24
        gates: [root.width * 0.14]
        possessed: root.possessed
    }
    Ledge {
        anchors.fill: parent
        pixelSize: root.grain
        blaze: root.blaze
        world: root
    }
}
