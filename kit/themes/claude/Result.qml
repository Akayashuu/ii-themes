import QtQuick
import qs.modules.kit.core

Item {
    property string label
    property string value
    property real ratio
    property color ink: Style.accent
    property color valueInk: Style.neutral
    width: parent?.width ?? 0
    height: 17
    KitLabel {
        width: 72
        elide: Text.ElideMiddle
        text: label
    }
    GaugeBar {
        x: 75
        y: 1
        width: Math.max(36, Math.min(90, parent.width - 83 - amount.implicitWidth))
        ratio: parent.ratio
        fillColor: ink
    }
    KitLabel {
        id: amount
        anchors.right: parent.right
        font.pixelSize: 11
        color: valueInk
        text: value
    }
}
