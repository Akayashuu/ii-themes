import QtQuick
import qs.modules.kit.core

Rectangle {
    id: root
    property Theme theme: null
    color: theme?.card ?? Style.card

    Row {
        anchors.centerIn: parent
        spacing: 6

        Repeater {
            model: root.theme ? [root.theme.accent, root.theme.text, root.theme.positive, root.theme.alert] : []
            delegate: Rectangle {
                required property color modelData
                width: 18
                height: 18
                color: modelData
            }
        }
    }
}
