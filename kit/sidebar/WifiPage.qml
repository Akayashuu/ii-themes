import QtQuick
import Quickshell
import qs.services
import qs.modules.common
import qs.modules.kit.controls
import qs.modules.kit.core

SidePage {
    id: root
    property var networks: Network.friendlyWifiNetworks
    property bool scanning: Network.wifiScanning
    property bool wired: Network.ethernet
    property string watched: ""
    readonly property var current: networks.find(network => network.active) ?? null
    readonly property bool joining: Network.wifiConnectTarget !== null && !(Network.wifiConnectTarget?.active ?? true)

    title: "Wi-Fi"
    status: joining ? Lang.tr("Connecting") : current ? Lang.tr("Connected") : scanning ? Lang.tr("Searching") : wired ? Lang.tr("Cable plugged in") : Lang.tr("Offline")
    program: wired ? Config.options.apps.networkEthernet : Config.options.apps.network

    function join(network) {
        if (!network.active)
            Network.connectToWifiNetwork(network);
    }

    Plate {
        width: parent.width

        Sonar {
            width: parent.width
            seeking: root.scanning || root.joining
            watched: root.watched
            blips: root.networks.filter(network => network.ssid !== "").map(network => ({
                        key: network.ssid,
                        name: network.ssid,
                        icon: "wifi",
                        reach: 0.36 + 0.6 * (1 - Math.min(100, network.strength) / 100),
                        lit: network.active
                    }))
            onPicked: key => root.join(root.networks.find(network => network.ssid === key))
        }
        SideHeading {
            text: root.networks.length === 0 ? root.scanning ? Lang.tr("Listening to the airwaves") : Lang.tr("No network") : Lang.many(root.networks.length, "%1 network in range", "%1 networks in range")

            KitButton {
                icon: "sync"
                text: root.scanning ? Lang.tr("Searching…") : Lang.tr("Search")
                enabled: !root.scanning
                onClicked: Network.rescanWifi()
            }
        }
    }

    Plate {
        width: parent.width
        visible: root.networks.length > 0

        Repeater {
            model: ScriptModel {
                values: root.networks
            }
            delegate: WifiRow {
                required property var modelData
                network: modelData
                onJoined: root.join(network)
                onHoveredChanged: root.watched = hovered ? network.ssid : root.watched === network.ssid ? "" : root.watched
            }
        }
    }
}
