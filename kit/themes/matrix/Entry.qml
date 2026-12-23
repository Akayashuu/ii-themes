import QtQuick
import qs.modules.kit.core

Item {
    property string label
    property string value
    property real ratio
    property color ink: Style.accent
    property color valueInk: Style.neutral
    width: parent.width
    height: 17
    KitLabel {
        width: 86
        elide: Text.ElideMiddle
        text: label
    }
    KitLabel {
        x: 92
        font.pixelSize: 11
        color: ink
        text: "▮".repeat(Math.round(Math.min(1, ratio) * 8)).padEnd(8, "▯")
    }
    KitLabel {
        anchors.right: parent.right
        font.pixelSize: 11
        color: valueInk
        text: value
    }
}
