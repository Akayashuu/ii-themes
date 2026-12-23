import QtQuick
import qs.modules.kit.core

Rectangle {
    default property alias content: screen.data
    property bool hot: false
    height: screen.implicitHeight + 26
    color: Style.skin.plate
    border.width: 1
    border.color: hot ? Style.alert : Style.skin.edge
    Column {
        id: screen
        x: 14
        y: 13
        width: parent.width - 28
        spacing: 7
    }
}
