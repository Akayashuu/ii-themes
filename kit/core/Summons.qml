import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

Scope {
    id: root
    required property string name
    required property string noun
    required property bool opened

    signal called(bool open)

    IpcHandler {
        target: root.name

        function toggle(): void {
            root.called(!root.opened);
        }

        function close(): void {
            root.called(false);
        }

        function open(): void {
            root.called(true);
        }
    }

    GlobalShortcut {
        name: `${root.name}Toggle`
        description: Lang.tr("Toggles %1 on press", root.noun)
        onPressed: root.called(!root.opened)
    }
    GlobalShortcut {
        name: `${root.name}Open`
        description: Lang.tr("Opens %1 on press", root.noun)
        onPressed: root.called(true)
    }
    GlobalShortcut {
        name: `${root.name}Close`
        description: Lang.tr("Closes %1 on press", root.noun)
        onPressed: root.called(false)
    }
}
