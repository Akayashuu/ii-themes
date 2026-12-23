import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.modules.common
import qs.modules.kit.core
import qs.services

Scope {
    id: root
    property bool pinned: Config.options.osk.pinnedOnStartup

    Loader {
        active: GlobalStates.oskOpen
        onActiveChanged: {
            if (!active)
                Ydotool.releaseAllKeys();
        }

        sourceComponent: PanelWindow {
            id: shelf
            visible: !GlobalStates.screenLocked
            readonly property real berth: stage.moored ? 0 : Appearance.sizes.elevationMargin
            exclusiveZone: root.pinned ? stage.implicitHeight + (stage.moored ? 0 : berth * 2 - Appearance.sizes.hyprlandGapsOut) : 0
            implicitHeight: stage.implicitHeight + berth * 2
            color: "transparent"
            WlrLayershell.namespace: "quickshell:osk"
            WlrLayershell.layer: WlrLayer.Overlay
            mask: Region {
                item: stage
            }

            anchors {
                bottom: true
                left: true
                right: true
            }

            Component.onCompleted: GlobalFocusGrab.addPersistent(shelf)
            Component.onDestruction: GlobalFocusGrab.removePersistent(shelf)

            KeyboardStage {
                id: stage
                anchors.centerIn: parent
                width: implicitWidth
                height: implicitHeight
                focus: true
                shore: shelf.width
                pinned: root.pinned
                Keys.onEscapePressed: GlobalStates.oskOpen = false
                onPinToggled: root.pinned = !root.pinned
                onClosed: GlobalStates.oskOpen = false
            }
        }
    }

    Summons {
        name: "osk"
        noun: Lang.tr("the on screen keyboard")
        opened: GlobalStates.oskOpen
        onCalled: open => GlobalStates.oskOpen = open
    }
}
