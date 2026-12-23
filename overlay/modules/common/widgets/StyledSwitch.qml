import QtQuick
import qs.modules.kit.settings
import qs.modules.kit.sidebar

UpstreamStyledSwitch {
    id: root

    implicitWidth: Outfit.worn ? 50 : 52 * scale
    implicitHeight: Outfit.worn ? 28 : 32 * scale
    background.visible: !Outfit.worn
    indicator.visible: !Outfit.worn

    Loader {
        anchors.fill: parent
        active: Outfit.worn
        sourceComponent: SideSwitch {
            on: root.checked
        }
    }
}
