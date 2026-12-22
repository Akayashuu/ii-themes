import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root
    required property string host
    required property var disks
    required property real refreshSeconds
    property bool active: false
    property bool online: false
    property bool unreachable: false
    property var ram: null
    property var swap: null
    property var mounts: []
    property var battery: null
    property real cpuUsage: -1
    property var pendingMounts: []
    property var pendingBattery: null
    property var previousCpu: null

    function storage(total, free, used = total - free) {
        return { total, free, used };
    }

    function updateCpu(total, idle) {
        if (previousCpu && total > previousCpu.total)
            cpuUsage = 1 - (idle - previousCpu.idle) / (total - previousCpu.total);
        previousCpu = { total, idle };
    }

    function parseLine(line) {
        const [kind, ...fields] = line.split(" ");
        const numbers = fields.map(Number);
        switch (kind) {
        case "ram":
            ram = storage(numbers[0], numbers[1]);
            break;
        case "swap":
            swap = storage(numbers[0], numbers[1]);
            break;
        case "cpu":
            updateCpu(numbers[0], numbers[1]);
            break;
        case "battery":
            pendingBattery = { percentage: numbers[0], charging: fields[1] === "Charging" };
            break;
        case "disk":
            pendingMounts.push(Object.assign({ mount: fields.slice(3).join(" ") }, storage(numbers[0], numbers[2], numbers[1])));
            break;
        case "end":
            mounts = pendingMounts;
            battery = pendingBattery;
            pendingMounts = [];
            pendingBattery = null;
            online = true;
            unreachable = false;
            break;
        }
    }

    function reset() {
        online = false;
        cpuUsage = -1;
        previousCpu = null;
        pendingMounts = [];
        pendingBattery = null;
    }

    function restart() {
        retryTimer.stop();
        reset();
        unreachable = false;
        sampler.running = active;
    }

    onActiveChanged: restart()
    Component.onCompleted: restart()

    Process {
        id: sampler
        command: ["bash", Qt.resolvedUrl("monitor.sh").toString().replace(/^file:\/\//, ""), root.host, String(root.refreshSeconds), ...root.disks]
        stdout: SplitParser {
            onRead: line => root.parseLine(line)
        }
        onExited: {
            if (!root.active)
                return;
            root.reset();
            root.unreachable = true;
            retryTimer.restart();
        }
    }

    Timer {
        id: retryTimer
        interval: 3000
        onTriggered: sampler.running = root.active
    }
}
