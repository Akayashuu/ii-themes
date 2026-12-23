import QtQuick
import qs
import qs.modules.kit.core
import qs.modules.kit.widgets

Surface {
    id: root
    surface: "widgets"
    opacity: GlobalStates.overlayOpen ? 1 : 0
    themed: Component {
        WidgetTray {}
    }
    original: Component {
        UpstreamOverlayTaskbar {}
    }

    Behavior on opacity {
        enabled: Style.animated
        NumberAnimation {
            duration: 160
        }
    }
}
