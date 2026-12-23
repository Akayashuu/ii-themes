import QtQuick
import qs.modules.kit.core

Item {
    property string label
    property string value
    property color ink: Style.text
    width: parent.width
    height: 17
    KitLabel {
        color: Style.neutral
        text: label
    }
    KitLabel {
        anchors.right: parent.right
        color: ink
        text: value
    }
}
