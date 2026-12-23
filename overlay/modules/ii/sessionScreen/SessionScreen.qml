import QtQuick
import Quickshell
import qs.modules.kit.core
import qs.modules.kit.session

Scope {
    Surface {
        surface: "session"
        themed: Component {
            SessionDoor {}
        }
        original: Component {
            UpstreamSessionScreen {}
        }
    }
}
