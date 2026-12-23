import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property size size
    required property bool taken
    readonly property color tone: Qt.alpha(Style.skin.glow, taken ? 0.9 : 1)

    component Rail: Rectangle {
        width: parent.width
        height: 3
        color: root.tone
    }
    component Flank: Rectangle {
        width: 1
        height: parent.height
        color: Qt.alpha(Style.skin.glow, 0.35)
    }

    Rail {
        y: -height
    }
    Rail {
        y: parent.height
    }
    Flank {
        x: -width
    }
    Flank {
        x: parent.width
    }
}
