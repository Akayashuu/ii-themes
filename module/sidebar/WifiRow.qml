import QtQuick
import qs
import qs.services
import qs.modules.kit.core

SideRow {
    id: root
    required property var network
    property bool unfolded: false
    readonly property bool asking: network.askingPassword
    readonly property bool joining: Network.wifiConnectTarget === network && !network.active

    signal joined()

    icon: network.isSecure ? "lock" : "wifi"
    name: network.ssid || "Réseau masqué"
    note: network.active ? "Connecté" : asking ? "Mot de passe demandé" : joining ? "Connexion…" : network.isSecure ? "" : "Réseau ouvert"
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
            text: root.network.frequency > 5900 ? "6 GHz" : root.network.frequency > 4900 ? "5 GHz" : root.network.frequency > 0 ? "2,4 GHz" : ""
        },
        SignalBars {
            anchors.verticalCenter: parent?.verticalCenter
            strength: root.network.strength
            ink: root.lit ? root.skin.glow : root.skin.ink
        }
    ]

    SideField {
        id: field
        width: parent.width
        visible: root.asking
        height: 32
        secret: true
        label: "Mot de passe"
        onSubmitted: root.submit()
        onAbandoned: root.abandon()
    }
    Row {
        anchors.right: parent.right
        spacing: 6

        SideButton {
            visible: root.asking
            text: "Annuler"
            onClicked: root.abandon()
        }
        SideButton {
            visible: root.asking
            icon: "check"
            text: "Se connecter"
            lit: true
            enabled: field.text !== ""
            onClicked: root.submit()
        }
        SideButton {
            visible: root.network.active && !root.network.isSecure
            icon: "open_in_new"
            text: "Portail"
            hint: "Ouvrir la page de connexion du réseau"
            onClicked: {
                Network.openPublicWifiPortal();
                GlobalStates.sidebarRightOpen = false;
            }
        }
        SideButton {
            visible: root.network.active
            icon: "close"
            text: "Se déconnecter"
            tone: Style.alert
            onClicked: Network.disconnectWifiNetwork()
        }
    }
}
