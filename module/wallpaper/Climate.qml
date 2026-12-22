pragma Singleton

import QtQuick
import Quickshell
import qs.services
import qs.modules.kit.core

Singleton {
    id: root
    readonly property real effort: Math.max(0, Math.min(1, ResourceUsage.cpuUsage))
    readonly property real memory: Math.max(0, Math.min(1, ResourceUsage.memoryUsedPercentage))
    readonly property bool overwhelmed: effort * 100 > Settings.values.warnings.cpu || memory * 100 > Settings.values.warnings.ram
    readonly property var vitals: ({
        name: "",
        awake: true,
        asleep: false,
        level: Math.round(memory * 20) / 20,
        agitation: Math.round(effort * 10) / 10,
        stormy: overwhelmed
    })
    property var relief: [0.2, 0.4, 0.6, 0.3, 0.5, 0.8, 0.6, 0.4, 0.3, 0.5, 0.7, 0.5]
    property real gathered: 0
    property int samples: 0

    Timer {
        running: true
        repeat: true
        interval: 5000
        onTriggered: {
            root.gathered += root.effort;
            root.samples++;
            if (root.samples < 60)
                return;
            root.relief = [...root.relief.slice(1), Math.min(1, 0.15 + root.gathered / root.samples * 1.4)];
            root.gathered = 0;
            root.samples = 0;
        }
    }
}
