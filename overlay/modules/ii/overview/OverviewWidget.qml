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

    Surface {
        id: shown
        dressed: Settings.values.overview !== "ii"
        themed: Component {
            Atlas {
                screen: root.screen
                host: root.host
                searching: !root.visible
            }
        }
        original: Component {
            UpstreamOverviewWidget {
                screen: root.screen
            }
        }
    }
}
