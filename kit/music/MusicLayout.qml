import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property Track track

    implicitWidth: drawn.implicitWidth
    implicitHeight: drawn.implicitHeight

    Loader {
        id: drawn
        anchors.fill: parent
        sourceComponent: ({ islands, capsule, strip })[Style.panelForm] ?? horizon
    }

    Component {
        id: horizon
        MusicPlayer {
            track: root.track
        }
    }
    Component {
        id: islands
        MusicSheet {
            track: root.track
        }
    }
    Component {
        id: capsule
        MusicConsole {
            track: root.track
        }
    }
    Component {
        id: strip
        MusicRibbon {
            track: root.track
        }
    }
}
