import QtQuick
import qs.modules.kit.core

Item {
    id: root
    readonly property int depth: 10
    readonly property int notch: Style.pixelated ? 3 : 0
    readonly property color rim: Qt.tint(Style.barGround, Style.skin.edge)

    Rectangle {
        visible: root.notch > 0
        x: 6
        y: 6
        width: root.width
        height: root.height
        color: Qt.alpha("#000000", 0.35)
    }
    Rectangle {
        x: root.notch
        width: root.width - root.notch * 2
        height: root.height
        radius: root.notch ? 0 : 20
        color: root.rim
    }
    Rectangle {
        visible: root.notch > 0
        y: root.notch
        width: root.width
        height: root.height - root.notch * 2
        color: root.rim
    }
    Rectangle {
        readonly property int rim: root.notch || 1
        x: rim
        y: rim
        width: root.width - rim * 2
        height: root.height - rim * 2
        radius: root.notch ? 0 : 19
        color: Style.barGround
    }
}
