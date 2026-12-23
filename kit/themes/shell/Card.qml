import QtQuick
import qs.modules.kit.core

Rectangle {
    default property alias content: stack.data
    property alias spacing: stack.spacing
    implicitHeight: stack.implicitHeight + 24
    radius: 16
    color: Style.band

    Column {
        id: stack
        x: 14
        y: 12
        width: parent.width - 28
        spacing: 6
    }
}
