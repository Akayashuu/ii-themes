import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property bool active
    width: Style.pixelated ? 8 : 2

    Rectangle {
        id: block
        anchors.fill: parent
        visible: root.active
        color: Style.skin.glow
        opacity: 0.75
    }

    SequentialAnimation {
        running: root.active && root.visible
        loops: Animation.Infinite
        onRunningChanged: block.visible = root.active

        PauseAnimation {
            duration: 530
        }
        PropertyAction {
            target: block
            property: "visible"
            value: false
        }
        PauseAnimation {
            duration: 420
        }
        PropertyAction {
            target: block
            property: "visible"
            value: true
        }
    }
}
