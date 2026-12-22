import QtQuick
import qs.modules.kit.core
import qs.modules.kit.overview

Item {
    id: root
    required property var screen

    readonly property Item host: parent

    onHostChanged: {
        if (host)
            host.z = -1;
    }

    implicitWidth: shown.implicitWidth
    implicitHeight: shown.implicitHeight

    Loader {
        id: shown
        sourceComponent: Settings.values.overview !== "ii" ? themed : original
    }

    Component {
        id: themed
        Atlas {
            screen: root.screen
            host: root.host
            searching: !root.visible
        }
    }

    Component {
        id: original
        UpstreamOverviewWidget {
            screen: root.screen
        }
    }
}
