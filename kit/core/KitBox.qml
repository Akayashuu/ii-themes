import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    default property alias items: column.data
    property alias spacing: column.spacing
    property int padding: 11

    implicitWidth: column.implicitWidth + padding * 2
    implicitHeight: column.implicitHeight + padding * 2
    radius: Style.pixelated ? 0 : 10
    border.width: Style.pixelated ? 1 : 0
    border.color: Style.line
    color: Style.inset

    ColumnLayout {
        id: column
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            margins: root.padding
        }
        spacing: 11
    }
}
