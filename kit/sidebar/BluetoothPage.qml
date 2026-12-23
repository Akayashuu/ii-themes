import QtQuick
import Quickshell
import Quickshell.Bluetooth
import qs.services
import qs.modules.common
import qs.modules.kit.controls
import qs.modules.kit.core

SidePage {
    id: root
    property var devices: BluetoothStatus.friendlyDeviceList
    property bool available: BluetoothStatus.available
    property bool scanning: Bluetooth.defaultAdapter?.discovering ?? false
    property string watched: ""
    readonly property int linked: devices.filter(device => device.connected).length

    title: "Bluetooth"
    status: !available ? Lang.tr("No adapter") : linked > 0 ? Lang.many(linked, "Connected", "%1 devices") : scanning ? Lang.tr("Searching") : Lang.tr("Nothing connected")
    program: Config.options.apps.bluetooth

    function identify(device) {
        return device.address ?? device.name;
    }

    Plate {
        width: parent.width

        Sonar {
            width: parent.width
            seeking: root.available && root.scanning
            origin: root.available ? "bluetooth" : "bluetooth_disabled"
            watched: root.watched
            blips: root.devices.map(device => ({
                        key: root.identify(device),
                        name: device.name || Lang.tr("Unknown device"),
                        icon: Icons.getBluetoothDeviceMaterialSymbol(device.icon || ""),
                        reach: device.connected ? 0.42 : device.paired ? 0.7 : 0.94,
                        lit: device.connected
                    }))
            onPicked: key => {
                const device = root.devices.find(candidate => root.identify(candidate) === key);
                if (!device.connected)
                    device.connect();
            }
        }
        SideHeading {
            text: !root.available ? Lang.tr("This machine has no Bluetooth") : root.devices.length === 0 ? Lang.tr("No device in sight") : Lang.many(root.devices.length, "%1 device in sight", "%1 devices in sight")

            KitButton {
                visible: root.available
                icon: "sync"
                text: root.scanning ? Lang.tr("Stop") : Lang.tr("Search")
                lit: root.scanning
                onClicked: Bluetooth.defaultAdapter.discovering = !Bluetooth.defaultAdapter.discovering
            }
        }
    }

    Plate {
        width: parent.width
        visible: root.devices.length > 0

        Repeater {
            model: ScriptModel {
                values: root.devices
            }
            delegate: BluetoothRow {
                required property var modelData
                device: modelData
                onHoveredChanged: root.watched = hovered ? root.identify(device) : root.watched === root.identify(device) ? "" : root.watched
            }
        }
    }
}
