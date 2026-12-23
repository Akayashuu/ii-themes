import QtQuick
import qs.modules.kit.core

Meter {
    id: root
    property real step: 0.05

    signal moved(real ratio)

    function aim(position) {
        moved(Math.max(0, Math.min(1, position / width)));
    }

    MouseArea {
        id: grip
        readonly property int reach: 5
        anchors.fill: parent
        anchors.margins: -reach
        cursorShape: Qt.PointingHandCursor
        preventStealing: true
        onPressed: event => root.aim(event.x - reach)
        onPositionChanged: event => root.aim(event.x - reach)
        onWheel: event => root.moved(Math.max(0, Math.min(1, root.ratio + Math.sign(event.angleDelta.y) * root.step)))
    }
}
