import QtQuick
import Qt5Compat.GraphicalEffects
import qs.modules.common
import qs.modules.kit.core

Rectangle {
    id: root
    readonly property bool floating: Config.options.bar.cornerStyle === 1

    anchors.fill: parent
    anchors.margins: floating ? Appearance.sizes.hyprlandGapsOut : 0
    radius: floating ? Appearance.rounding.windowRounding : 0
    color: Config.options.bar.showBackground ? Style.barGround : "transparent"
    clip: true
    layer.enabled: radius > 0
    layer.effect: OpacityMask {
        maskSource: Rectangle {
            width: root.width
            height: root.height
            radius: root.radius
        }
    }
}
