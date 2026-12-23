import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs
import qs.modules.common

PanelWindow {
    id: root
    readonly property var chosen: Config.options.notifications.forceMonitor
    readonly property string monitor: chosen?.enable ? chosen.name : Hyprland.focusedMonitor?.name ?? ""

    visible: Notices.waiting.length > 0 && !GlobalStates.screenLocked
    screen: Quickshell.screens.find(candidate => candidate.name === monitor) ?? null
    color: "transparent"
    exclusiveZone: 0
    implicitWidth: 460
    WlrLayershell.namespace: "quickshell:notificationPopup"
    WlrLayershell.layer: WlrLayer.Overlay

    anchors {
        top: true
        right: !stack.central
        bottom: true
    }

    mask: Region {
        item: stack.contentItem
    }

    NoticeStack {
        id: stack
        anchors.fill: parent
        anchors.margins: 10
        anchors.leftMargin: central ? 10 : 20
        anchors.rightMargin: form === "strip" ? 0 : 10
    }
}
