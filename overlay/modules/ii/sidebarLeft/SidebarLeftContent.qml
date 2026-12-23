import QtQuick
import qs.modules.kit.assistant
import qs.modules.kit.core

FocusScope {
    id: root
    required property var scopeRoot
    anchors.fill: parent

    function focusActiveItem() {
        content.item.focusActiveItem();
    }

    Surface {
        id: content
        anchors.fill: parent
        focus: true
        surface: "assistant"
        dressed: Surfaces.themed("assistant") && Surfaces.themed("shell")
        themed: Component {
            AssistantStage {
                scopeRoot: root.scopeRoot
            }
        }
        original: Component {
            UpstreamSidebarLeftContent {
                scopeRoot: root.scopeRoot
            }
        }
    }
}
