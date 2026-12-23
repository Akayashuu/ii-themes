import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property bool on
    readonly property var skin: Style.skin

    implicitWidth: 42
    implicitHeight: 22

    Slab {
        anchors.fill: parent
        raised: false
        color: root.on ? root.skin.glow : Qt.tint(Style.barGround, Qt.alpha(root.skin.ink, 0.26))
    }
    Slab {
        x: root.on ? parent.width - width - 4 : 4
        y: 4
        width: 16
        height: 14
        raised: false
        color: root.on ? root.skin.facing(root.skin.glow) : root.skin.ink

        Behavior on x {
            enabled: Style.animated
            NumberAnimation {
                duration: 140
                easing.type: Easing.OutCubic
            }
        }
    }
}
