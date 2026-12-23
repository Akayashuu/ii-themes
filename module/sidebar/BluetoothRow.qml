import QtQuick
import qs.modules.common
import qs.modules.kit.core

SideRow {
    id: root
    required property var device
    readonly property int charge: device.batteryAvailable ? Math.round(device.battery * 100) : -1

    icon: Icons.getBluetoothDeviceMaterialSymbol(device.icon || "")
    name: device.name || "Appareil inconnu"
    note: device.connected ? "Connecté" : device.pairing ? "Association…" : device.paired ? "Déjà associé" : ""
    lit: device.connected
    onClicked: open = !open

    tail: [
        KitLabel {
            anchors.verticalCenter: parent?.verticalCenter
            visible: root.charge >= 0
            color: root.charge <= 15 ? Style.alert : root.skin.ink
            text: `${root.charge} %`
        },
        Meter {
            anchors.verticalCenter: parent?.verticalCenter
            visible: root.charge >= 0
            width: 38
            height: 9
            ratio: root.charge / 100
            ink: root.charge <= 15 ? Style.alert : root.skin.glow
        },
        KitIcon {
            anchors.verticalCenter: parent?.verticalCenter
            name: root.open ? "keyboard_arrow_up" : "keyboard_arrow_down"
            iconSize: 18
            color: root.skin.dim
        }
    ]

    Row {
        anchors.right: parent.right
        spacing: 6

        SideButton {
            icon: root.device.paired ? "delete" : "add"
            text: root.device.paired ? "Oublier" : "Associer"
            onClicked: root.device.paired ? root.device.forget() : root.device.pair()
        }
        SideButton {
            icon: root.device.connected ? "close" : "check"
            text: root.device.connected ? "Déconnecter" : "Connecter"
            lit: !root.device.connected
            onClicked: root.device.connected ? root.device.disconnect() : root.device.connect()
        }
    }
}
