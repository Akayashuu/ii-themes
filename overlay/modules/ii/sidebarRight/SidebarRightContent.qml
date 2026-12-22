import QtQuick
import qs.modules.kit.sidebar

FocusScope {
    focus: true

    Loader {
        anchors.fill: parent
        focus: true
        sourceComponent: Drawer.themed ? themed : original
    }

    Component {
        id: themed
        KitSidebar {}
    }

    Component {
        id: original
        UpstreamSidebarRightContent {}
    }
}
