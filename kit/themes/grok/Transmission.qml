import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property var vitals
    required property real ground
    required property var crew
    property real targetX: width - 70
    property real targetY: 108
    readonly property bool sending: vitals.agitation > 0.5
    readonly property int grain: 3
    readonly property real mouthX: dish.x + dish.width * 0.8
    readonly property real mouthY: dish.y + grain * 2
    property int beat: 0

    Timer {
        running: root.visible && root.sending && Style.animated
        repeat: true
        interval: 90
        onTriggered: root.beat++
    }

    PixelSprite {
        id: dish
        x: Math.round(root.width * 0.3 / root.grain) * root.grain
        y: Math.round(root.ground / root.grain) * root.grain - implicitHeight + root.grain
        pixelSize: root.grain
        inks: ({ "w": root.crew.w, "s": root.crew["#"], "d": Qt.darker(root.crew["#"], 1.6), "r": root.sending && root.beat % 6 < 3 ? Style.skin.glow : Qt.darker(root.crew["#"], 1.6) })
        frames: [[
            ".w.......r.",
            ".ww.....d..",
            ".wsw...d...",
            ".wssw.d....",
            "..wssd.....",
            "..wsssw....",
            "...wwsww...",
            ".....wwww..",
            "....dd.....",
            "....dd.....",
            "...dddd....",
            "..dddddd..."
        ]]
    }

    Repeater {
        model: root.sending ? 7 : 0
        delegate: Rectangle {
            required property int index
            readonly property real path: (root.beat * 0.025 + index / 7) % 1
            readonly property real wobble: Math.sin(path * 22 + root.beat * 0.2) * 7 * (1 - path)
            x: Math.round((root.mouthX + (root.targetX - root.mouthX) * path + wobble * 0.4) / root.grain) * root.grain
            y: Math.round((root.mouthY + (root.targetY - root.mouthY) * path + wobble) / root.grain) * root.grain
            width: root.grain * (index % 2 ? 1 : 2)
            height: width
            opacity: path > 0.85 ? (1 - path) / 0.15 : 1
            color: index % 3 ? Style.skin.sky : Style.skin.glow
        }
    }
}
