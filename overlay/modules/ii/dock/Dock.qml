import QtQuick
import Quickshell
import qs.modules.kit.core
import qs.modules.kit.dock

Scope {
    Surface {
        surface: "dock"
        themed: Component {
            DockDoor {}
        }
        original: Component {
            UpstreamDock {}
        }
    }
}
