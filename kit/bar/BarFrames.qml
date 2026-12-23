import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs
import qs.modules.common
import qs.modules.kit.core

Scope {
    id: root

    function show(open) {
        GlobalStates.barOpen = open;
    }

    Variants {
        model: {
            const chosen = Config.options.bar.screenList ?? [];
            return chosen.length === 0 ? Quickshell.screens : Quickshell.screens.filter(screen => chosen.includes(screen.name));
        }
        LazyLoader {
            id: berth
            required property ShellScreen modelData
            active: GlobalStates.barOpen && !GlobalStates.screenLocked
            component: BarWindow {
                screen: berth.modelData
            }
        }
    }

    IpcHandler {
        target: "bar"

        function toggle(): void {
            root.show(!GlobalStates.barOpen);
        }
        function close(): void {
            root.show(false);
        }
        function open(): void {
            root.show(true);
        }
    }

    GlobalShortcut {
        name: "barToggle"
        description: Lang.tr("Toggles bar on press")
        onPressed: root.show(!GlobalStates.barOpen)
    }
    GlobalShortcut {
        name: "barOpen"
        description: Lang.tr("Opens bar on press")
        onPressed: root.show(true)
    }
    GlobalShortcut {
        name: "barClose"
        description: Lang.tr("Closes bar on press")
        onPressed: root.show(false)
    }
}
