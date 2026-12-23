import QtQuick
import qs.modules.kit.controls

SideRow {
    id: root
    signal toggled(bool on)

    onClicked: toggled(!lit)
    tail: KitSwitch {
        on: root.lit
    }
}
