import QtQuick
import Quickshell
import qs.modules.kit.cheatsheet
import qs.modules.kit.core

Scope {
    Surface {
        surface: "cheatsheet"
        themed: Component {
            CheatsheetDoor {}
        }
        original: Component {
            UpstreamCheatsheet {}
        }
    }
}
