pragma Singleton

import QtQuick
import Quickshell

Singleton {
    function isHeldBy(window) {
        const content = window?.contentItem;
        const holder = content?.Window.activeFocusItem ?? null;
        return holder !== null && holder !== content.parent;
    }
}
