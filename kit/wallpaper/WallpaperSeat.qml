import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs
import qs.modules.kit.core

Scope {
    id: root
    required property var window
    readonly property bool themed: Settings.ready && Settings.values.wallpaper !== "ii"
    readonly property var workspace: Hyprland.monitorFor(window.modelData)?.activeWorkspace ?? null
    readonly property bool deserted: (workspace?.toplevels.values.length ?? 0) === 0
    readonly property bool hidden: (workspace?.hasFullscreen ?? false) || GlobalStates.screenLocked
    readonly property Item picture: findPicture(window.contentItem)
    readonly property Item ground: picture?.parent ?? window.contentItem

    function findPicture(item) {
        for (const child of Array.from(item.children)) {
            const found = child.usedFractionX !== undefined ? child : findPicture(child);
            if (found)
                return found;
        }
        return null;
    }

    Binding {
        when: root.themed && root.picture !== null
        target: root.picture
        property: "opacity"
        value: 0
    }

    Loader {
        parent: root.ground
        anchors.fill: parent
        z: -1
        active: root.themed
        sourceComponent: Wallpaper {
            deserted: root.deserted
            hidden: root.hidden
        }
    }

    DesktopPlugs {
        parent: root.ground
        anchors.fill: parent
        z: root.themed ? -1 : 0
        visible: !root.hidden
        deserted: root.deserted
    }
}
