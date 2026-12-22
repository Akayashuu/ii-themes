import QtQuick
import QtQuick.Layouts

Rectangle {
    default property alias items: row.data

    implicitWidth: row.implicitWidth + 20
    implicitHeight: row.implicitHeight + 10
    radius: Style.pixelated ? 0 : height / 2
    border.width: Style.pixelated ? 1 : 0
    border.color: Style.line
    color: Style.inset

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 7
    }
}
