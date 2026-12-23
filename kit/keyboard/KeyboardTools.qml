import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.core

Grid {
    id: root
    required property KeyboardStage stage
    spacing: 8

    KitButton {
        icon: "keep"
        hint: Lang.tr("Keep the keyboard above the windows")
        lit: root.stage.pinned
        onClicked: root.stage.pinToggled()
    }
    KitButton {
        icon: "keyboard_hide"
        hint: Lang.tr("Close")
        onClicked: root.stage.closed()
    }
}
