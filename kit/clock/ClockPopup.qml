import QtQuick
import qs.modules.kit.core

KitPopup {
    id: root
    slot: "clock.popup"
    panel: Style.panoramic ? panorama : classic

    property Component panorama: Component {
        ClockWorld {}
    }

    property Component classic: Component {
        ClockPanel {}
    }
}
