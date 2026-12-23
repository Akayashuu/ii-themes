pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root
    readonly property int grain: 50
    property int listeners: 0
    property int count: 0

    signal struck()

    function strideOf(interval) {
        return Math.max(1, Math.round(interval / grain));
    }

    Timer {
        running: root.listeners > 0
        repeat: true
        interval: root.grain
        onTriggered: {
            root.count++;
            root.struck();
        }
    }
}
