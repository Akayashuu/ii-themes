import QtQuick
import qs.modules.ii.onScreenKeyboard
import qs.modules.kit.controls
import qs.modules.kit.core
import qs.services

OskKey {
    id: root
    readonly property string sign: isBackspace ? "backspace" : isEnter ? "keyboard_return" : ""
    readonly property string letter: Ydotool.shiftMode === 0 ? keyData.label : Ydotool.shiftMode === 2 && keyData.labelCaps || keyData.labelShift || keyData.label
    readonly property bool plain: shape === "normal" || shape === "space"
    readonly property color face: toggled ? Style.skin.facing(Style.skin.glow) : Style.skin.ink

    signal struck()

    rippleEnabled: false
    opacity: enabled ? 1 : 0
    onDownChanged: {
        if (down)
            struck();
    }

    background: Slab {
        pressed: root.down || root.toggled
        color: root.toggled || root.down ? Style.skin.glow : Tones.blend(Style.barGround, Style.skin.ink, (root.plain ? 0.18 : 0.1) + (root.hovered ? 0.1 : 0))
    }

    contentItem: Item {
        KitIcon {
            anchors.centerIn: parent
            visible: root.sign !== ""
            name: root.sign
            iconSize: 20
            lively: false
            color: caption.color
        }
        KitLabel {
            id: caption
            anchors.centerIn: parent
            anchors.verticalCenterOffset: root.down ? 1 : -1
            visible: root.sign === ""
            font.pixelSize: root.letter.length === 1 ? 17 : Style.noteSize
            font.weight: Font.DemiBold
            color: root.down ? Style.skin.facing(Style.skin.glow) : root.face
            text: root.letter
        }
    }
}
