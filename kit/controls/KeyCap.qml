import QtQuick
import qs.modules.kit.core

Slab {
    id: root
    property string text: ""
    property bool lit: false
    property real textSize: Style.noteSize

    implicitWidth: Math.max(implicitHeight, label.implicitWidth + 14)
    implicitHeight: textSize + 13
    color: lit ? Style.skin.glow : Tones.blend(Style.barGround, Style.skin.ink, 0.2)

    KitLabel {
        id: label
        anchors.centerIn: parent
        anchors.verticalCenterOffset: root.raised && root.notch ? -1 : 0
        font.pixelSize: root.textSize
        font.weight: Font.DemiBold
        color: root.lit ? Style.skin.facing(Style.skin.glow) : Style.skin.ink
        text: root.text
    }
}
