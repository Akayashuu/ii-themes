import QtQuick
import qs.modules.common
import qs.modules.kit.controls
import qs.modules.kit.core

SideRow {
    id: root
    required property var device
    readonly property int charge: device.batteryAvailable ? Math.round(device.battery * 100) : -1

    icon: Icons.getBluetoothDeviceMaterialSymbol(device.icon || "")
    name: device.name || Lang.tr("Unknown device")
    note: device.connected ? Lang.tr("Connected") : device.pairing ? Lang.tr("Pairing…") : device.paired ? Lang.tr("Already paired") : ""
    lit: device.connected
    onClicked: open = !open

    tail: [
        KitLabel {
            anchors.verticalCenter: parent?.verticalCenter
            visible: root.charge >= 0
            color: root.charge <= 15 ? root.skin.alarm : root.skin.ink
            text: Lang.percent(root.charge)
        },
        Meter {
            anchors.verticalCenter: parent?.verticalCenter
            visible: root.charge >= 0
            width: 38
            height: 9
            ratio: root.charge / 100
            ink: root.charge <= 15 ? root.skin.alarm : root.skin.glow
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

        KitButton {
            icon: root.device.paired ? "delete" : "add"
            text: root.device.paired ? Lang.tr("Forget") : Lang.tr("Pair")
            onClicked: root.device.paired ? root.device.forget() : root.device.pair()
        }
        KitButton {
            icon: root.device.connected ? "close" : "check"
            text: root.device.connected ? Lang.tr("Disconnect") : Lang.tr("Connect")
            lit: !root.device.connected
            onClicked: root.device.connected ? root.device.disconnect() : root.device.connect()
        }
    }
}
