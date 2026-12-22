import QtQuick
import QtQuick.Layouts

RowLayout {
    id: root
    required property string icon
    required property string label
    required property string value
    property color tone: Style.text
    spacing: 7

    KitIcon {
        iconSize: 13
        color: Style.faint
        name: root.icon
    }
    KitLabel {
        Layout.fillWidth: true
        caps: true
        text: root.label
    }
    KitLabel {
        caps: true
        font.pixelSize: 12
        color: root.tone
        text: root.value
    }
}
