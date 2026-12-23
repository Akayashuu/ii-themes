import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.outfit

Item {
    id: root
    property string iconText: ""
    property bool enableShadow: true
    readonly property alias hovered: hover.hovered

    signal clicked(event: var)

    anchors.verticalCenter: parent.verticalCenter
    implicitWidth: face.implicitWidth
    implicitHeight: face.implicitHeight

    HoverHandler {
        id: hover
    }

    Loader {
        id: face
        sourceComponent: Outfit.worn ? squared : rounded
    }

    Component {
        id: squared

        KitButton {
            implicitWidth: 48
            implicitHeight: 48
            icon: root.iconText
            onClicked: event => root.clicked(event)
        }
    }
    Component {
        id: rounded

        UpstreamToolbarPairedFab {
            enableShadow: root.enableShadow
            iconText: root.iconText
            onClicked: event => root.clicked(event)
        }
    }
}
