import QtQuick
import qs.modules.common.widgets

StyledFlickable {
    id: root
    default property alias content: stack.data

    clip: true
    contentHeight: stack.implicitHeight + 48

    Column {
        id: stack
        x: 28
        y: 20
        width: root.width - 56
        spacing: 16
    }
}
