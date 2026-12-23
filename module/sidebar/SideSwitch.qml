import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property bool on
    readonly property var skin: Style.skin

    implicitWidth: Style.roomy ? 50 : 42
    implicitHeight: Style.roomy ? 28 : 22

    Slab {
        anchors.fill: parent
        raised: false
        color: root.on ? root.skin.glow : Qt.tint(Style.footing, Qt.alpha(root.skin.ink, 0.26))
    }
    Slab {
        x: root.on ? parent.width - width - 4 : 4
        y: 4
        width: Style.roomy ? 20 : 16
        height: parent.height - 8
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
