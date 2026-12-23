import QtQuick
import qs.modules.kit.core

Item {
    id: root
    property alias player: heard.player
    property var points: []

    implicitHeight: card.implicitHeight

    Track {
        id: heard
        watched: true
        levels: Array.from({ length: Math.min(24, root.points.length) }, (unused, index) => Math.min(1, root.points[Math.floor(index * root.points.length / 24)] / 1000))
    }

    Slot {
        id: card
        anchors.fill: parent
        anchors.margins: 10
        shaped: true
        name: "music.player"
        given: ({ track: heard })
        fallback: Component {
            MusicLayout {}
        }
    }
}
