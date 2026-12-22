import QtQuick
import QtQuick.Layouts
import qs.modules.common

ColumnLayout {
    id: root
    required property var machine
    required property var settings
    required property bool active
    required property var columnWidths
    property bool separated: false
    signal columnMeasured(string metric, real width)
    spacing: 8

    readonly property var metrics: machine.metrics ?? settings.metrics
    readonly property var visibleMetrics: metrics.filter(metric => metric !== "swap" || !machineMonitor.online || machineMonitor.swap?.total > 0)

    readonly property var status: {
        if (machineMonitor.unreachable)
            return { icon: "cloud_off", label: "Hors ligne" };
        if (!machineMonitor.online)
            return { icon: "sync", label: "Connexion…" };
        if (machineMonitor.battery && machine.battery !== false)
            return { icon: machineMonitor.battery.charging ? "battery_charging_full" : "battery_full", label: `${machineMonitor.battery.percentage}%` };
        return null;
    }

    MachineMonitor {
        id: machineMonitor
        host: root.machine.host ?? ""
        disks: root.metrics.includes("disk") ? (root.machine.disks ?? ["auto"]) : []
        refreshSeconds: Math.max(1, root.settings.refreshSeconds)
        active: root.active
    }

    Rectangle {
        visible: root.separated
        Layout.fillWidth: true
        implicitHeight: 1
        color: Appearance.colors.colOutlineVariant
    }

    RowLayout {
        Layout.fillWidth: true

        MachineRow {
            header: true
            icon: root.machine.icon ?? "dns"
            label: root.machine.name ?? root.machine.host ?? "Machine"
        }
        Item {
            Layout.fillWidth: true
        }
        MachineRow {
            visible: root.status !== null
            icon: root.status?.icon ?? ""
            label: root.status?.label ?? ""
        }
    }

    RowLayout {
        spacing: 16

        Repeater {
            model: root.visibleMetrics
            delegate: MetricColumn {
                required property string modelData
                metric: modelData
                monitor: machineMonitor
                fields: root.machine.fields ?? root.settings.fields
                warningPercentage: root.settings.warnings[modelData] ?? 101
                Layout.alignment: Qt.AlignTop
                Layout.preferredWidth: Math.max(implicitWidth, root.columnWidths[modelData] ?? 0)
                onImplicitWidthChanged: root.columnMeasured(modelData, implicitWidth)
            }
        }
    }
}
