import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property size size
    required property bool taken

    Loader {
        id: drawn
        anchors.fill: parent
        sourceComponent: ({ islands, capsule, strip })[Style.panelForm] ?? horizon
    }

    Component {
        id: horizon
        CaptureMarch {
            size: root.size
            taken: root.taken
        }
    }
    Component {
        id: islands
        CaptureHandles {
            size: root.size
            taken: root.taken
        }
    }
    Component {
        id: capsule
        CaptureBrackets {
            size: root.size
            taken: root.taken
        }
    }
    Component {
        id: strip
        CaptureRails {
            size: root.size
            taken: root.taken
        }
    }
}
