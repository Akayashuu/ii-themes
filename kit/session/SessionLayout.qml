import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property var departure
    required property var vitals

    Loader {
        anchors.fill: parent
        sourceComponent: ({ islands, capsule, strip })[Style.panelForm] ?? horizon
    }

    Component {
        id: horizon
        SessionParade {
            departure: root.departure
            vitals: root.vitals
        }
    }
    Component {
        id: islands
        SessionBoard {
            departure: root.departure
            vitals: root.vitals
        }
    }
    Component {
        id: capsule
        SessionMenu {
            departure: root.departure
            vitals: root.vitals
        }
    }
    Component {
        id: strip
        SessionBand {
            departure: root.departure
            vitals: root.vitals
        }
    }
}
