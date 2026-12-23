import QtQuick
import qs.modules.kit.core

Rectangle {
    id: root
    required property int place
    required property bool current

    width: number.implicitWidth + 14
    height: 28
    color: current ? Style.skin.glow : Style.barGround

    PixelText {
        id: number
        anchors.centerIn: parent
        pixelSize: 2
        text: root.place
        color: root.current ? Style.skin.facing(Style.skin.glow) : Style.skin.ink
    }
}
