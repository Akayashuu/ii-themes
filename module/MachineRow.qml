import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.common.widgets

RowLayout {
    id: root
    required property string icon
    required property string label
    property string value: ""
    property bool warning: false
    property bool header: false
    readonly property color contentColor: warning ? Appearance.colors.colError : Appearance.colors.colOnSurfaceVariant
    spacing: header ? 5 : 4

    MaterialSymbol {
        text: root.icon
        iconSize: Appearance.font.pixelSize.large
        color: root.contentColor
    }
    StyledText {
        text: root.label
        color: root.contentColor
        font.weight: root.header ? Font.DemiBold : Font.Normal
        font.pixelSize: root.header ? Appearance.font.pixelSize.normal : Appearance.font.pixelSize.small
    }
    StyledText {
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignRight
        visible: root.value !== ""
        text: root.value
        color: root.contentColor
    }
}
