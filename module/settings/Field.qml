import QtQuick
import qs.modules.kit.core

Item {
    id: root
    default property alias content: slot.data
    property string name: ""
    readonly property bool stacked: width < 600

    width: parent?.width ?? 0
    implicitHeight: slot.y + slot.height

    KitLabel {
        y: root.stacked ? 0 : (Style.controlHeight - height) / 2
        width: root.stacked ? parent.width : 200
        elide: Text.ElideRight
        font.weight: Font.DemiBold
        color: Style.skin.ink
        text: root.name
    }
    Flow {
        id: slot
        x: root.stacked ? 0 : 212
        y: root.stacked ? 28 : 0
        width: parent.width - x
        spacing: 8
    }
}
