import QtQuick
import qs.modules.ii.machines

StyledPopup {
    id: root

    MachinesPanel {
        anchors.centerIn: parent
        active: root.active
    }
}
