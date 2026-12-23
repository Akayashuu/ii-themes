import QtQuick
import qs.modules.common.widgets

Item {
    id: root
    required property string name
    property color color: Style.muted
    property int iconSize: 14
    property int grain: 2
    property bool lively: true
    readonly property var frames: Style.pixelated ? PixelArt.icons[name] ?? null : null

    implicitWidth: frames ? sprite.implicitWidth : iconSize
    implicitHeight: frames ? sprite.implicitHeight : symbol.implicitHeight

    PixelSprite {
        id: sprite
        visible: root.frames !== null
        frames: !root.frames ? [[]] : root.lively ? root.frames : [root.frames[0]]
        pixelSize: root.grain
        color: root.color
    }
    MaterialSymbol {
        id: symbol
        width: root.iconSize
        clip: true
        visible: root.frames === null
        iconSize: root.iconSize
        fill: 1
        color: root.color
        text: root.name
    }
}
