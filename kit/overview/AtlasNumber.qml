import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.core

Slab {
    id: root
    required property var spot
    anchors.centerIn: parent
    visible: !spot.settled
    width: number.implicitWidth + 28
    height: number.implicitHeight + 22
    color: spot.current ? Style.skin.glow : Qt.alpha(Style.barGround, 0.82)
    raised: spot.current

    PixelText {
        id: number
        anchors.centerIn: parent
        pixelSize: Math.max(2, Math.round((root.parent?.height ?? 200) / 48))
        text: root.spot.place
        color: root.spot.current ? Style.skin.facing(Style.skin.glow) : Style.skin.ink
    }
}
