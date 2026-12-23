import QtQuick

ShaderEffect {
    id: root
    required property var vitals
    required property list<var> clusters
    property color tint: "#ffffff"
    property color blaze: tint
    property real swirl: 0
    readonly property var heart: clusters[1]
    readonly property vector2d extent: Qt.vector2d(width, height)
    readonly property real side: Style.edge
    readonly property real grain: 2
    readonly property real heat: vitals.level
    readonly property real middle: (heart.from + heart.to) / 2
    readonly property real reach: (heart.to - heart.from) / 2 + (Style.vertical ? 32 : 34)
    readonly property real rise: (Style.vertical ? width : height) - 4
    readonly property real bend: Style.vertical ? 4.4 : 2.6

    fragmentShader: Qt.resolvedUrl("../shaders/brink.frag.qsb")

    Beat {
        running: root.visible
        interval: 90
        onTriggered: root.swirl = (root.swirl + 0.06 + root.vitals.agitation * 0.18) % 6283.18
    }
}
