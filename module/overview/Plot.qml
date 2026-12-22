import QtQuick
import qs.modules.kit.core

PixelScene {
    property int grain: 4
    property var look: null

    vitals: ({ name: "", awake: true, asleep: false, stormy: false, level: 0, agitation: 0 })
    still: true
    pixelSize: 1
    width: Math.ceil((parent?.width ?? 0) / grain)
    height: Math.ceil((parent?.height ?? 0) / grain)
    scale: grain
    transformOrigin: Item.TopLeft

    onLookChanged: requestPaint()
}
