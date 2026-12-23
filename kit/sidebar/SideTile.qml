import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.core

Item {
    id: root
    required property int place
    required property string icon
    required property string name
    required property string status
    required property bool lit
    required property bool wide
    required property bool split
    required property bool available
    required property bool hovered
    required property bool pressed
    readonly property var skin: Style.skin
    readonly property bool filled: lit && !split
    readonly property color face: filled ? skin.facing(skin.glow) : skin.ink

    opacity: available ? 1 : 0.38

    Slot {
        anchors.fill: parent
        name: "kit.tile"
        given: ({ place: root.place, lit: root.filled, hovered: root.hovered, pressed: root.pressed })
        fallback: Component {
            Slab {
                property int place
                property bool lit
                property bool hovered
                color: lit ? hovered ? Qt.lighter(Style.skin.glow, 1.12) : Style.skin.glow : Qt.tint(Style.barGround, Qt.alpha(Style.skin.ink, hovered ? 0.2 : 0.1))
            }
        }
    }

    Item {
        readonly property int sweep: (Drawer.beat * 9 - root.place * 24) % 720
        visible: root.filled && Style.pixelated && sweep > 0 && sweep < root.width
        x: sweep
        y: 3
        width: Math.min(9, root.width - x)
        height: parent.height - 6
        opacity: 0.35

        Rectangle {
            width: 3
            height: parent.height
            color: "#ffffff"
        }
        Rectangle {
            x: 6
            visible: parent.width > 8
            width: 3
            height: parent.height
            color: "#ffffff"
        }
    }

    Item {
        id: badge
        x: root.wide ? 8 : (parent.width - width) / 2
        y: (parent.height - height) / 2 + (root.pressed ? 1 : 0)
        width: 40
        height: 40

        Slab {
            anchors.fill: parent
            visible: root.split
            raised: false
            color: root.lit ? root.skin.glow : Qt.tint(Style.barGround, Qt.alpha(root.skin.ink, 0.22))
        }
        KitIcon {
            anchors.centerIn: parent
            name: root.icon
            grain: 3
            iconSize: 24
            lively: root.lit
            color: root.lit ? root.skin.facing(root.skin.glow) : root.skin.ink
        }
    }

    Column {
        visible: root.wide
        anchors.verticalCenter: parent.verticalCenter
        x: badge.x + badge.width + 9
        width: parent.width - x - 8
        spacing: 1

        KitLabel {
            width: parent.width
            elide: Text.ElideRight
            font.pixelSize: 13
            font.weight: Font.Bold
            color: root.face
            text: root.name
        }
        KitLabel {
            width: parent.width
            visible: text !== ""
            elide: Text.ElideRight
            font.pixelSize: 11
            color: root.filled ? root.face : root.skin.dim
            text: root.status
        }
    }
}
