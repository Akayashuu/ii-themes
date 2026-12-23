import QtQuick
import qs.modules.kit.core
import qs.modules.kit.wallpaper

Item {
    id: root
    clip: true

    Loader {
        width: parent.width
        height: 240
        y: Math.round(Math.max(root.height - height, Math.min(0, root.height / 2 - Style.theme.focalHeight)))
        active: Style.panoramic
        sourceComponent: Backdrop {
            module: "sidebar"
            vitals: Climate.vitals
            relief: Climate.relief
        }
    }
    Loader {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 78
        active: !Style.panoramic
        sourceComponent: KitScene {
            module: "sidebar"
            vitals: Climate.vitals
        }
    }
}
