import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.modules.kit.core
import qs.services

Scope {
    id: root
    property bool opened: false

    Loader {
        active: root.opened
        sourceComponent: PanelWindow {
            id: sheet
            exclusiveZone: 0
            color: "transparent"
            WlrLayershell.namespace: "quickshell:cheatsheet"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
            mask: Region {
                item: stage
            }

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            Component.onCompleted: GlobalFocusGrab.addDismissable(sheet)
            Component.onDestruction: GlobalFocusGrab.removeDismissable(sheet)

            Connections {
                target: GlobalFocusGrab
                function onDismissed() {
                    root.opened = false;
                }
            }

            CheatsheetStage {
                id: stage
                anchors.centerIn: parent
                width: Math.round(Math.min(parent.width * 0.86, 1680))
                height: Math.round(Math.min(parent.height * 0.84, 980))
                onClosed: root.opened = false
            }
        }
    }

    Summons {
        name: "cheatsheet"
        noun: Lang.tr("the keyboard shortcuts")
        opened: root.opened
        onCalled: open => root.opened = open
    }
}
