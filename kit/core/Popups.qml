pragma Singleton

import Quickshell

Singleton {
    property int count: 0
    readonly property bool any: count > 0

    function opened() {
        count++;
    }

    function closed() {
        count--;
    }
}
