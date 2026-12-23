import QtQuick
import Quickshell
import qs.modules.kit.core
import qs.modules.kit.keyboard

Scope {
    Surface {
        surface: "keyboard"
        themed: Component {
            KeyboardDoor {}
        }
        original: Component {
            UpstreamOnScreenKeyboard {}
        }
    }
}
