import QtQuick
import Quickshell

Column {
    id: root
    required property string name
    property var given: ({})

    Repeater {
        model: ScriptModel {
            values: Plugs.into(root.name)
        }
        delegate: Plug {
            required property string modelData
            width: parent?.width ?? 0
            visible: filled
            module: modelData
            outlet: root.name
            given: root.given
        }
    }
}
