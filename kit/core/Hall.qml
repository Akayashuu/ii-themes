import QtQuick

Panorama {
    id: root
    property string title: ""
    property string status: ""
    readonly property int skyline: Style.panoramic ? Style.skin.clearing : 142

    module: "sidebar"

    Loader {
        y: 52
        width: parent.width
        height: 90
        active: !Style.panoramic
        sourceComponent: KitScene {
            module: root.module
            vitals: root.vitals
        }
    }

    PixelText {
        visible: root.status !== ""
        x: 18
        y: 20
        text: root.status
        color: Style.skin.sky
        shade: Style.skin.skyShade
    }
    PixelText {
        visible: root.title !== ""
        x: 18
        y: 46
        pixelSize: Math.max(2, Math.min(4, Math.floor((root.width - 36) / (glyphs.length + 1))))
        text: root.title
        color: Style.skin.sky
        shade: Style.skin.skyShade
    }
}
