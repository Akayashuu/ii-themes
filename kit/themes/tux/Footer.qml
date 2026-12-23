import QtQuick
import qs.modules.kit.core

Item {
    property string hint
    property string action
    width: parent.width
    height: 15
    Log {
        color: Style.muted
        text: hint
    }
    Log {
        anchors.right: parent.right
        color: Style.accent
        text: action
    }
}
