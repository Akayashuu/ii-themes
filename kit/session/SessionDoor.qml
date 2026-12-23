import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs
import qs.modules.kit.core
import qs.services

Scope {
    id: root

    function show(open) {
        GlobalStates.sessionOpen = open;
    }

    Connections {
        target: GlobalStates
        function onScreenLockedChanged() {
            if (GlobalStates.screenLocked)
                root.show(false);
        }
    }

    Loader {
        active: GlobalStates.sessionOpen
        onActiveChanged: {
            if (active)
                SessionWarnings.refresh();
        }
        sourceComponent: PanelWindow {
            readonly property var place: Quickshell.screens.find(candidate => candidate.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]

            implicitWidth: place?.width ?? 0
            implicitHeight: place?.height ?? 0
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "quickshell:session"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            anchors {
                top: true
                left: true
                right: true
            }

            SessionStage {
                anchors.fill: parent
                onClosed: root.show(false)
            }
        }
    }

    Summons {
        name: "session"
        noun: Lang.tr("the session menu")
        opened: GlobalStates.sessionOpen
        onCalled: open => root.show(open)
    }
}
