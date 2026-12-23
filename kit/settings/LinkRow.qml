import QtQuick
import qs.modules.kit.controls

Flow {
    id: root
    required property var links

    width: parent?.width ?? 0
    spacing: 8

    Repeater {
        model: root.links.filter(link => link.url !== "")
        delegate: KitButton {
            required property var modelData
            icon: modelData.icon
            text: modelData.text
            hint: modelData.url
            onClicked: Qt.openUrlExternally(modelData.url)
        }
    }
}
