import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property var vitals
    required property list<var> clusters
    required property list<var> frames
    required property var crew
    property alias tint: hole.tint
    property alias blaze: hole.blaze

    Brink {
        id: hole
        anchors.fill: parent
        vitals: root.vitals
        clusters: root.clusters
    }

    PixelSprite {
        id: stray
        readonly property real shore: root.clusters[0].to
        readonly property real room: hole.middle - hole.reach - shore
        visible: room > implicitWidth * 2
        interval: 700
        frames: root.frames
        inks: root.crew
        x: Math.round(shore + (room - implicitWidth) * (0.5 + 0.22 * Math.sin(hole.swirl * 0.31)))
        y: Math.round((root.height - implicitHeight) * (0.5 + 0.3 * Math.sin(hole.swirl * 0.47 + 1)))
    }
}
