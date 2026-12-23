import QtQuick
import qs
import qs.services
import qs.modules.kit.controls
import qs.modules.kit.core

SideRow {
    id: root
    required property var network
    property bool unfolded: false
    readonly property bool asking: network.askingPassword
    readonly property bool joining: Network.wifiConnectTarget === network && !network.active

    signal joined()

    icon: network.isSecure ? "lock" : "wifi"
    name: network.ssid || Lang.tr("Hidden network")
    note: network.active ? Lang.tr("Connected") : asking ? Lang.tr("Password required") : joining ? Lang.tr("Connecting…") : network.isSecure ? "" : Lang.tr("Open network")
    lit: network.active
    open: asking || unfolded && network.active
    enabled: !joining || asking
    onClicked: {
        if (network.active)
            unfolded = !unfolded;
        else if (!asking)
            joined();
    }
    onAskingChanged: {
        if (asking)
            field.take();
    }

    function submit() {
        if (field.text !== "")
            Network.changePassword(network, field.text);
    }

    function abandon() {
        field.text = "";
        network.askingPassword = false;
    }

    tail: [
        KitLabel {
            anchors.verticalCenter: parent?.verticalCenter
            font.pixelSize: 11
            color: root.skin.dim
            text: root.network.frequency > 5900 ? "6 GHz" : root.network.frequency > 4900 ? "5 GHz" : root.network.frequency > 0 ? Lang.tr("2.4 GHz") : ""
        },
        SignalBars {
            anchors.verticalCenter: parent?.verticalCenter
            strength: root.network.strength
            ink: root.lit ? root.skin.glow : root.skin.ink
        }
    ]

    KitField {
        id: field
        width: parent.width
        visible: root.asking
        height: 32
        secret: true
        label: Lang.tr("Password")
        onSubmitted: root.submit()
        onAbandoned: root.abandon()
    }
    Row {
        anchors.right: parent.right
        spacing: 6

        KitButton {
            visible: root.asking
            text: Lang.tr("Cancel")
            onClicked: root.abandon()
        }
        KitButton {
            visible: root.asking
            icon: "check"
            text: Lang.tr("Connect")
            lit: true
            enabled: field.text !== ""
            onClicked: root.submit()
        }
        KitButton {
            visible: root.network.active && !root.network.isSecure
            icon: "open_in_new"
            text: Lang.tr("Portal")
            hint: Lang.tr("Open the sign-in page of the network")
            onClicked: {
                Network.openPublicWifiPortal();
                GlobalStates.sidebarRightOpen = false;
            }
        }
        KitButton {
            visible: root.network.active
            icon: "close"
            text: Lang.tr("Disconnect")
            tone: Style.skin.alarm
            onClicked: Network.disconnectWifiNetwork()
        }
    }
}
