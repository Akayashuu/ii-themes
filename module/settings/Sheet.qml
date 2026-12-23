import QtQuick
import qs.modules.common.widgets
import qs.modules.kit.core

StyledFlickable {
    id: root
    default property alias content: stack.data

    clip: true
    contentHeight: stack.implicitHeight + 16

    Column {
        id: stack
        width: root.width
        spacing: Style.skin.gap
    }
}
