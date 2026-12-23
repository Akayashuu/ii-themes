import QtQuick
import Quickshell
import qs.modules.kit.core

Item {
    id: root
    property bool deserted: true

    Repeater {
        model: ScriptModel {
            values: Plugs.into("desktop")
        }
        delegate: Plug {
            required property string modelData
            anchors.fill: parent
            module: modelData
            outlet: "desktop"
            given: ({ deserted: root.deserted })
        }
    }
}
