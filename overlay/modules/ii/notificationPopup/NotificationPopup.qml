import QtQuick
import Quickshell
import qs.modules.kit.core
import qs.modules.kit.notices

Scope {
    Surface {
        surface: "notices"
        themed: Component {
            NoticeWindow {}
        }
        original: Component {
            UpstreamNotificationPopup {}
        }
    }
}
