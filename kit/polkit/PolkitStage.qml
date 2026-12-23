import QtQuick
import qs.modules.kit.core

FocusScope {
    id: root
    Keys.onEscapePressed: plea.cancel()

    Plea {
        id: plea
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.alpha("#000000", 0.6)

        NumberAnimation on opacity {
            from: 0
            to: 1
            duration: 180
        }
    }

    Slot {
        id: sheet
        x: Math.round((parent.width - width) / 2)
        y: Math.round((parent.height - height) / 2)
        width: implicitWidth
        height: implicitHeight
        focus: true
        name: "polkit.sheet"
        given: ({ plea })
        fallback: Component {
            PolkitSheet {}
        }
        transform: Translate {
            id: arrival
        }

        NumberAnimation {
            running: Style.animated
            target: arrival
            property: "y"
            from: 40
            to: 0
            duration: 260
            easing.type: Easing.OutBack
        }
    }
}
