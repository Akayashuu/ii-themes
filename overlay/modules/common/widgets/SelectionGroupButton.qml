import QtQuick
import qs.modules.kit.outfit

UpstreamSelectionGroupButton {
    leftRadius: Outfit.corner(toggled || leftmost, height)
    rightRadius: Outfit.corner(toggled || rightmost, height)
}
