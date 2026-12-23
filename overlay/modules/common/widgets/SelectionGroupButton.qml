import QtQuick
import qs.modules.kit.settings

UpstreamSelectionGroupButton {
    leftRadius: Outfit.corner(toggled || leftmost, height)
    rightRadius: Outfit.corner(toggled || rightmost, height)
}
