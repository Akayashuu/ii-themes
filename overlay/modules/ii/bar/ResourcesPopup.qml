import QtQuick
import qs.modules.kit.core
import qs.modules.kit.machines

KitPopup {
    slot: "machines.popup"
    panel: Component {
        MachinesPanel {}
    }
}
