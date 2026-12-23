import QtQuick
import qs
import qs.modules.ii.bar
import qs.modules.kit.core
import qs.services

Grid {
    id: root
    readonly property bool vertical: Style.vertical
    readonly property int whole: vertical ? width : 56
    readonly property int half: vertical ? width / 2 : 30
    readonly property bool muted: Audio.sink?.audio?.muted ?? false
    readonly property bool deaf: Audio.source?.audio?.muted ?? false
    readonly property color ink: GlobalStates.sidebarRightOpen ? Style.skin.glow : Style.skin.ink

    columns: vertical ? 1 : 3
    horizontalItemAlignment: Grid.AlignHCenter
    verticalItemAlignment: Grid.AlignVCenter

    function toggleSidebar() {
        GlobalStates.sidebarRightOpen = !GlobalStates.sidebarRightOpen;
    }

    BarButton {
        width: root.whole
        icon: root.muted ? "volume_off" : "volume_up"
        text: Math.round(Audio.value * 100)
        ink: root.muted ? Style.skin.alarm : Style.skin.ink
        onClicked: Audio.toggleMute()
    }
    HyprlandXkbIndicator {
        vertical: root.vertical
        color: root.ink
    }
    Flow {
        width: root.vertical ? root.width : root.half * (BluetoothStatus.available ? 4 : 3)

        BarButton {
            width: root.half
            icon: root.deaf ? "mic_off" : "mic"
            ink: root.deaf ? Style.skin.alarm : Style.skin.ink
            onClicked: Audio.toggleMicMute()
        }
        BarButton {
            width: root.half
            icon: Network.materialSymbol
            ink: root.ink
            onClicked: root.toggleSidebar()
        }
        BarButton {
            width: root.half
            visible: BluetoothStatus.available
            icon: BluetoothStatus.connected ? "bluetooth_connected" : BluetoothStatus.enabled ? "bluetooth" : "bluetooth_disabled"
            ink: root.ink
            onClicked: root.toggleSidebar()
        }
        BarButton {
            width: BluetoothStatus.available || !root.vertical ? root.half : root.whole
            icon: Notifications.silent ? "notifications_paused" : "notifications"
            text: !BluetoothStatus.available && Notifications.unread > 0 ? Math.min(99, Notifications.unread) : ""
            ink: Notifications.unread > 0 && !Notifications.silent ? Style.skin.glow : root.ink
            onClicked: root.toggleSidebar()
        }
    }
}
