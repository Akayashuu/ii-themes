import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property real ratio
    property string icon: ""
    property string name: ""
    property string value: ""
    property color ink: Style.skin.glow
    property real step: 0.05

    signal moved(real ratio)

    width: parent?.width ?? 0
    implicitHeight: Style.roomy ? 54 : 40
    opacity: enabled ? 1 : 0.4

    KitIcon {
        id: mark
        anchors.verticalCenter: parent.verticalCenter
        x: 4
        name: root.icon
        iconSize: 20
        lively: false
        color: Style.skin.ink
    }
    KitLabel {
        x: 36
        y: 2
        font.weight: Font.Bold
        color: Style.skin.ink
        text: root.name
    }
    KitLabel {
        anchors.right: parent.right
        y: 2
        color: Style.noteInk
        text: root.value
    }
    KitGrip {
        x: 36
        y: Style.roomy ? 34 : 24
        width: parent.width - x
        height: Style.roomy ? 14 : 12
        ratio: root.ratio
        ink: root.ink
        step: root.step
        onMoved: ratio => root.moved(ratio)
    }
}
