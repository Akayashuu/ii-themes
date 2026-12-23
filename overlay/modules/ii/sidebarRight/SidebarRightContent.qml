import QtQuick
import qs.modules.kit.core
import qs.modules.kit.sidebar

FocusScope {
    focus: true

    Surface {
        anchors.fill: parent
        focus: true
        dressed: Drawer.themed
        themed: Component {
            KitSidebar {}
        }
        original: Component {
            UpstreamSidebarRightContent {}
        }
    }
}
