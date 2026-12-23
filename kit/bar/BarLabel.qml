import QtQuick
import qs.modules.common
import qs.modules.kit.core

KitLabel {
    font.family: Style.pixelated ? Appearance.font.family.main : Style.family
    font.pixelSize: 14
    font.weight: Font.DemiBold
    color: Style.skin.ink
}
