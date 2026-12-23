import QtQuick
import qs.modules.kit.sidebar

Flow {
    id: root
    required property var options
    property var value

    signal picked(var value)

    spacing: 8

    Repeater {
        model: root.options
        delegate: SideButton {
            required property var modelData
            icon: modelData.icon ?? ""
            text: modelData.text
            hint: modelData.hint ?? ""
            lit: modelData.value === root.value
            onClicked: root.picked(modelData.value)
        }
    }
}
