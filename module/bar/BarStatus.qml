import QtQuick
import qs
import qs.modules.ii.bar
import qs.modules.kit.core
import qs.services

Column {
    id: root
    readonly property bool muted: Audio.sink?.audio?.muted ?? false
    readonly property bool deaf: Audio.source?.audio?.muted ?? false
    readonly property color ink: GlobalStates.sidebarRightOpen ? Style.skin.glow : Style.skin.ink

    function toggleSidebar() {
        GlobalStates.sidebarRightOpen = !GlobalStates.sidebarRightOpen;
    }

    BarButton {
        width: root.width
        icon: root.muted ? "volume_off" : "volume_up"
        text: Math.round(Audio.value * 100)
        ink: root.muted ? Style.skin.alarm : Style.skin.ink
        onClicked: Audio.toggleMute()
    }
    HyprlandXkbIndicator {
        anchors.horizontalCenter: parent.horizontalCenter
        vertical: true
        color: root.ink
    }
    Flow {
        width: parent.width

        BarButton {
            width: root.width / 2
            icon: root.deaf ? "mic_off" : "mic"
            ink: root.deaf ? Style.skin.alarm : Style.skin.ink
            onClicked: Audio.toggleMicMute()
        }
        BarButton {
            width: root.width / 2
            icon: Network.materialSymbol
            ink: root.ink
            onClicked: root.toggleSidebar()
        }
        BarButton {
            width: root.width / 2
            visible: BluetoothStatus.available
            icon: BluetoothStatus.connected ? "bluetooth_connected" : BluetoothStatus.enabled ? "bluetooth" : "bluetooth_disabled"
            ink: root.ink
            onClicked: root.toggleSidebar()
        }
        BarButton {
            width: BluetoothStatus.available ? root.width / 2 : root.width
            icon: Notifications.silent ? "notifications_paused" : "notifications"
            text: !BluetoothStatus.available && Notifications.unread > 0 ? Math.min(99, Notifications.unread) : ""
            ink: Notifications.unread > 0 && !Notifications.silent ? Style.skin.glow : root.ink
            onClicked: root.toggleSidebar()
        }
    }
}
