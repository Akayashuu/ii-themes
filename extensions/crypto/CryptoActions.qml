import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.core

Flow {
    spacing: 6

    KitButton {
        implicitHeight: 28
        icon: "tune"
        text: Lang.tr("Coins, alerts and wallets")
        onClicked: Crypto.openPopup()
    }
    KitButton {
        implicitHeight: 28
        icon: "show_chart"
        text: Lang.tr("Chart")
        onClicked: Crypto.openChart()
    }
    KitButton {
        implicitHeight: 28
        icon: "refresh"
        hint: Lang.tr("Refresh")
        onClicked: Crypto.refresh()
    }
}
