import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.core

MouseArea {
    id: root
    required property var departure
    required property int place
    property color stone: Qt.tint(Style.barGround, Qt.alpha(Style.skin.ink, 0.2))
    readonly property var entry: departure?.choices[place] ?? { icon: "", title: "" }
    readonly property bool chosen: departure?.chosen === place
    readonly property bool lit: chosen || containsMouse

    implicitWidth: 120
    implicitHeight: 120
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: departure.leave(place)
    onContainsMouseChanged: {
        if (containsMouse)
            departure.pointed = place;
        else if (departure.pointed === place)
            departure.pointed = -1;
    }

    Slab {
        anchors.fill: parent
        pressed: root.pressed
        color: root.chosen ? Style.skin.glow : root.containsMouse ? Qt.tint(root.stone, Qt.alpha(Style.skin.ink, 0.2)) : root.stone
    }
    KitIcon {
        anchors.centerIn: parent
        name: root.entry.icon
        grain: Math.max(3, Math.round(root.width / 20))
        iconSize: root.width * 0.42
        lively: root.lit
        color: root.chosen ? Style.skin.facing(Style.skin.glow) : Style.skin.ink
    }
}
