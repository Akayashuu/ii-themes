import QtQuick
import qs.modules.kit.core

PixelSprite {
    property bool resting: false
    color: resting ? Style.muted : "#d97757"
    inks: ({ "e": "#1f1e1b" })
}
