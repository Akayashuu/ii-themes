import QtQuick
import qs.modules.common.widgets

Item {
    id: root
    required property string name
    property color color: MachineSettings.muted
    property int iconSize: 14
    readonly property var frames: MachineSettings.ascii ? PixelArt.icons[name] ?? null : null
    readonly property Item shown: frames ? sprite : symbol

    implicitWidth: shown.implicitWidth
    implicitHeight: shown.implicitHeight

    PixelSprite {
        id: sprite
        visible: root.frames !== null
        frames: root.frames ?? [[]]
        color: root.color
    }
    MaterialSymbol {
        id: symbol
        visible: root.frames === null
        iconSize: root.iconSize
        fill: 1
        color: root.color
        text: root.name
    }
}
