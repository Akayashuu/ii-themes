import QtQuick
import qs.modules.kit.core

Column {
    property string label
    property string value
    property real ratio
    property color ink: Style.accent
    property color valueInk: Style.neutral
    width: parent.width
    spacing: 5
    Item {
        width: parent.width
        height: 17
        KitLabel {
            width: parent.width - amount.implicitWidth - 8
            elide: Text.ElideRight
            font.weight: Font.DemiBold
            text: `•  ${label}`
        }
        KitLabel {
            id: amount
            anchors.right: parent.right
            color: valueInk
            text: value
        }
    }
    GaugeBar {
        width: parent.width
        ratio: parent.ratio
        fillColor: ink
    }
}
