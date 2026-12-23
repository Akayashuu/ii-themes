pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.modules.kit.core

Singleton {
    id: root
    property list<var> persistent: []
    property list<var> dismissable: []
    readonly property bool typing: dismissable.some(window => Focus.isHeldBy(window))
    readonly property bool unfocusable: dismissable.every(window => !window?.focusable)

    signal dismissed()

    function dismiss() {
        dismissable = [];
        dismissed();
    }

    function addPersistent(window) {
        if (!persistent.includes(window))
            persistent.push(window);
    }

    function removePersistent(window) {
        const place = persistent.indexOf(window);
        if (place !== -1)
            persistent.splice(place, 1);
    }

    function addDismissable(window) {
        if (!dismissable.includes(window))
            dismissable.push(window);
    }

    function removeDismissable(window) {
        const place = dismissable.indexOf(window);
        if (place !== -1)
            dismissable.splice(place, 1);
    }

    HyprlandFocusGrab {
        windows: root.unfocusable || root.typing ? [...root.dismissable, ...root.persistent] : [...root.dismissable]
        active: root.dismissable.length > 0
        onCleared: root.dismiss()
    }
}
