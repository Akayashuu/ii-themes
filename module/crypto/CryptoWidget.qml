import QtQuick
import qs.modules.common
import qs.modules.kit.core

MouseArea {
    id: root
    implicitWidth: badge.implicitWidth
    implicitHeight: badge.implicitHeight
    hoverEnabled: !Config.options.bar.tooltips.clickToShow
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

    onPressed: event => {
        if (event.button === Qt.LeftButton)
            Crypto.openPopup();
        else if (event.button === Qt.RightButton)
            Crypto.openChart();
        else
            Crypto.refresh();
    }

    onWheel: event => {
        if (event.angleDelta.y > 0)
            Crypto.next();
        else
            Crypto.prev();
        event.accepted = true;
    }

    Slot {
        id: badge
        anchors.fill: parent
        name: "crypto.badge"
        fallback: Config.options.bar.vertical ? verticalBadge : horizontalBadge
    }

    KitPopup {
        hoverTarget: root
        slot: "crypto.popup"
        panel: Style.panoramic ? panorama : classic
    }

    Component {
        id: panorama
        CryptoWorld {}
    }

    Component {
        id: classic
        CryptoPanel {}
    }

    Component {
        id: horizontalBadge
        CryptoBadge {}
    }

    Component {
        id: verticalBadge
        CryptoVerticalBadge {}
    }
}
