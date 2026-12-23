import QtQuick
import qs.modules.kit.core

Column {
    property alias text: figure.text
    property alias remark: footnote.text
    property color ink: Style.text
    width: parent.width
    spacing: 3
    KitLabel {
        id: figure
        font.pixelSize: 34
        font.weight: Font.DemiBold
        color: ink
    }
    KitLabel {
        id: footnote
        width: parent.width
        elide: Text.ElideRight
        color: Style.neutral
    }
}
