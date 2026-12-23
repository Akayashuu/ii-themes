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
        readonly property int length: Style.vertical ? implicitHeight : implicitWidth
        readonly property int breadth: Style.vertical ? implicitWidth : implicitHeight
        readonly property real shore: root.clusters[0].to
        readonly property real room: hole.middle - hole.reach - shore
        readonly property real along: shore + (room - length) * (0.5 + 0.22 * Math.sin(hole.swirl * 0.31))
        readonly property real across: ((Style.vertical ? root.width : root.height) - breadth) * (0.5 + 0.3 * Math.sin(hole.swirl * 0.47 + 1))
        visible: room > length * 2
        interval: 700
        frames: root.frames
        inks: root.crew
        x: Math.round(Style.vertical ? across : along)
        y: Math.round(Style.vertical ? along : across)
    }
}
