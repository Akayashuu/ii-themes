import QtQuick
import qs.modules.common.panels.lock
import qs.modules.kit.core
import qs.modules.kit.lock

FocusScope {
    id: root
    required property LockContext context

    Surface {
        anchors.fill: parent
        focus: true
        surface: "lock"
        themed: Component {
            LockStage {
                context: root.context
            }
        }
        original: Component {
            UpstreamLockSurface {
                context: root.context
            }
        }
    }
}
