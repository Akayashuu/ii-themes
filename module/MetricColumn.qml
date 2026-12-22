import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: root
    required property string metric
    required property MachineMonitor monitor
    required property var fields
    required property real warningPercentage
    spacing: 4

    readonly property var headers: ({
        ram: { icon: "memory", label: "RAM" },
        swap: { icon: "swap_horiz", label: "Swap" },
        disk: { icon: "hard_drive", label: "Disque" },
        cpu: { icon: "planner_review", label: "CPU" }
    })

    readonly property var rows: {
        if (metric === "cpu")
            return [cpuRow()];
        if (metric === "disk" && monitor.mounts.length > 1)
            return monitor.mounts.map(mountRow);
        const storage = metric === "disk" ? monitor.mounts[0] : monitor[metric];
        return fields.map(field => storageRow(field, storage));
    }

    function gigabytes(kilobytes) {
        return (kilobytes / (1024 * 1024)).toFixed(metric === "disk" ? 0 : 1);
    }

    function percentage(storage) {
        return storage.total > 0 ? storage.used / storage.total * 100 : 0;
    }

    function cpuRow() {
        const known = monitor.online && monitor.cpuUsage >= 0;
        const usage = Math.round(monitor.cpuUsage * 100);
        return { icon: "bolt", label: "Charge :", value: known ? `${usage}%` : "--", warning: known && usage >= warningPercentage };
    }

    function mountRow(mount) {
        return {
            icon: "folder",
            label: mount.mount,
            value: monitor.online ? `${gigabytes(mount.used)} / ${gigabytes(mount.total)} GB` : "--",
            warning: monitor.online && percentage(mount) >= warningPercentage
        };
    }

    function storageRow(field, storage) {
        const presentation = {
            used: { icon: "clock_loader_60", label: "Utilisé :" },
            free: { icon: "check_circle", label: "Libre :" },
            total: { icon: "empty_dashboard", label: "Total :" },
            percent: { icon: "percent", label: "Occupé :" }
        }[field] ?? { icon: "help", label: `${field} ?` };
        const known = monitor.online && !!storage;
        let value = "--";
        if (known)
            value = field === "percent" ? `${Math.round(percentage(storage))}%` : `${gigabytes(storage[field] ?? 0)} GB`;
        return Object.assign({ value, warning: known && field !== "total" && percentage(storage) >= warningPercentage }, presentation);
    }

    MachineRow {
        header: true
        icon: root.headers[root.metric]?.icon ?? "help"
        label: root.headers[root.metric]?.label ?? root.metric
        Layout.bottomMargin: 4
    }

    Repeater {
        model: root.rows
        delegate: MachineRow {
            required property var modelData
            Layout.fillWidth: true
            icon: modelData.icon
            label: modelData.label
            value: modelData.value
            warning: modelData.warning
        }
    }
}
