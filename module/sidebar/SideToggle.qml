import QtQuick

SideRow {
    id: root
    signal toggled(bool on)

    onClicked: toggled(!lit)
    tail: SideSwitch {
        on: root.lit
    }
}
