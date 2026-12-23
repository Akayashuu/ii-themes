import QtQuick
import qs.modules.kit.core
import qs.modules.kit.polkit

FocusScope {
    id: root
    focus: true

    Surface {
        anchors.fill: parent
        focus: true
        surface: "polkit"
        themed: Component {
            PolkitStage {
                focus: true
            }
        }
        original: Component {
            UpstreamPolkitContent {}
        }
    }
}
