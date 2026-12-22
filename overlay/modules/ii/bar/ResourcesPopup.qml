import QtQuick
import qs.modules.kit.core
import qs.modules.kit.machines

KitPopup {
    id: root
    slot: "machines.popup"
    panel: Style.panoramic ? panorama : classic

    property Component panorama: Component {
        MachinesWorld {}
    }

    property Component classic: Component {
        MachinesPanel {}
    }
}
