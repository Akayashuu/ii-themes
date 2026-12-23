import QtQuick
import Quickshell
import qs.modules.kit.core

Column {
    id: root
    property int place: 1
    spacing: Style.skin.gap

    Repeater {
        model: ScriptModel {
            values: Plugs.into("clock")
        }
        delegate: Plate {
            id: plate
            required property string modelData
            required property int index
            width: root.width
            visible: plug.filled
            place: root.place + index
            title: Modules.titleOf(modelData)

            Plug {
                id: plug
                width: parent.width
                module: plate.modelData
                outlet: "clock"
            }
        }
    }
}
