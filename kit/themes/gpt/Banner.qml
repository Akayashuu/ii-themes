import QtQuick
import qs.modules.kit.core

Item {
    property string name
    property string model
    property string status
    width: parent.width
    height: 20
    Row {
        spacing: 6
        KitLabel {
            font.pixelSize: 16
            font.weight: Font.DemiBold
            text: name
        }
        KitLabel {
            font.pixelSize: 16
            color: Style.muted
            text: model
        }
    }
    KitLabel {
        anchors.right: parent.right
        y: 3
        color: Style.muted
        text: status
    }
}
