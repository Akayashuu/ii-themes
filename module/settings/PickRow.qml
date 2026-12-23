import QtQuick
import qs.modules.kit.core

Item {
    id: root
    property alias options: picker.options
    property alias value: picker.value
    property string name: ""
    readonly property bool stacked: width < 520
    readonly property int margin: stacked ? 0 : 170

    signal picked(var value)

    width: parent?.width ?? 0
    implicitHeight: picker.y + picker.implicitHeight

    KitLabel {
        y: root.stacked ? 0 : (30 - height) / 2
        width: root.stacked ? parent.width : root.margin - 12
        elide: Text.ElideRight
        font.weight: Font.Bold
        color: Style.skin.ink
        text: root.name
    }
    Picker {
        id: picker
        x: root.margin
        y: root.stacked ? 22 : 0
        width: parent.width - x
        onPicked: value => root.picked(value)
    }
}
