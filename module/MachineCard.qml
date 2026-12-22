import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: root
    required property var machine
    required property bool active
    spacing: 14

    readonly property var settings: MachineSettings.values
    readonly property var metrics: machine.metrics ?? settings.metrics
    readonly property var fields: machine.fields ?? settings.fields
    readonly property var gauges: metrics.filter(metric => metric !== "disk" && (metric !== "swap" || !machineMonitor.online || machineMonitor.swap?.total > 0))
    readonly property bool batteryVisible: machineMonitor.online && machineMonitor.battery !== null && machine.battery !== false

    readonly property var presentations: ({
        ram: { icon: "memory", label: "RAM", caption: "de RAM" },
        swap: { icon: "swap_horiz", label: "Swap", caption: "de swap" },
        cpu: { icon: "bolt", label: "CPU", caption: "de charge CPU" }
    })

    function amount(storage, field, decimals) {
        if (field === "percent")
            return { value: String(Math.round(storage.ratio * 100)), unit: "%" };
        return { value: ((storage[field] ?? 0) / (1024 * 1024)).toFixed(decimals), unit: "GB" };
    }

    function phrase(storage, field, decimals) {
        const { value, unit } = amount(storage, field, decimals);
        const wording = { used: "utilisés", free: "libres", total: "au total", percent: "" }[field] ?? "";
        return `${value} ${unit} ${wording}`.trim();
    }

    function summarize(storage, decimals) {
        if (fields.includes("used") && fields.includes("total"))
            return `${amount(storage, "used", decimals).value} / ${amount(storage, "total", decimals).value} GB`;
        const { value, unit } = amount(storage, fields[0] ?? "used", decimals);
        return `${value} ${unit}`;
    }

    function readStorage(storage, metric, presentation, decimals) {
        if (!machineMonitor.online || !storage)
            return Object.assign({ ratio: 0, warning: false, summary: "--", details: "", headline: { value: "--", unit: "" } }, presentation);
        const measured = Object.assign({ ratio: storage.total > 0 ? storage.used / storage.total : 0 }, storage);
        const [leading, ...secondary] = fields;
        const totalInCaption = secondary.includes("total");
        return Object.assign({}, presentation, {
            ratio: measured.ratio,
            warning: measured.ratio * 100 >= settings.warnings[metric],
            summary: summarize(measured, decimals),
            caption: totalInCaption ? `${presentation.caption} sur ${amount(measured, "total", decimals).value} GB` : presentation.caption,
            details: secondary.filter(field => field !== "total").map(field => phrase(measured, field, decimals)).join("  •  "),
            headline: amount(measured, leading ?? "used", decimals)
        });
    }

    function readMount(mount) {
        return readStorage(mount, "disk", { icon: "hard_drive", label: mount.mount }, 0);
    }

    function readCpu() {
        const known = machineMonitor.online && machineMonitor.cpuUsage >= 0;
        const percentage = Math.round(machineMonitor.cpuUsage * 100);
        return Object.assign({
            ratio: known ? machineMonitor.cpuUsage : 0,
            warning: known && percentage >= settings.warnings.cpu,
            summary: known ? `${percentage} %` : "--",
            details: "",
            headline: { value: known ? String(percentage) : "--", unit: known ? "%" : "" }
        }, presentations.cpu);
    }

    function read(metric) {
        if (metric === "cpu")
            return readCpu();
        return readStorage(machineMonitor[metric], metric, presentations[metric] ?? { icon: "help", label: metric, caption: metric }, 1);
    }

    readonly property var vitals: ({
        awake: machineMonitor.online,
        asleep: machineMonitor.unreachable,
        level: machineMonitor.ram?.total > 0 ? machineMonitor.ram.used / machineMonitor.ram.total : 0.4,
        agitation: Math.max(0, machineMonitor.cpuUsage),
        stormy: read("ram").warning
    })

    MachineMonitor {
        id: machineMonitor
        host: root.machine.host ?? ""
        disks: root.metrics.includes("disk") ? [].concat(root.machine.disks ?? "auto") : []
        refreshSeconds: Math.max(1, root.settings.refreshSeconds)
        active: root.active
    }

    RowLayout {
        Layout.fillWidth: true

        Rectangle {
            implicitWidth: identity.implicitWidth + 20
            implicitHeight: identity.implicitHeight + 10
            radius: MachineSettings.ascii ? 0 : height / 2
            border.width: MachineSettings.ascii ? 1 : 0
            border.color: MachineSettings.line
            color: MachineSettings.inset

            RowLayout {
                id: identity
                anchors.centerIn: parent
                spacing: 7

                MachineIcon {
                    iconSize: 15
                    color: machineMonitor.online ? MachineSettings.accent : MachineSettings.muted
                    name: root.machine.icon ?? "dns"
                }
                MachineLabel {
                    font.weight: Font.Medium
                    color: machineMonitor.online ? MachineSettings.text : MachineSettings.muted
                    text: root.machine.name ?? root.machine.host ?? "Machine"
                }
            }
        }
        Item {
            Layout.fillWidth: true
        }
        MachineIcon {
            visible: root.batteryVisible || machineMonitor.unreachable
            iconSize: 15
            color: MachineSettings.muted
            name: machineMonitor.unreachable ? "cloud_off" : machineMonitor.battery?.charging ? "battery_charging_full" : "battery_full"
        }
        MachineLabel {
            visible: text !== ""
            font.pixelSize: 12
            color: MachineSettings.muted
            text: {
                if (machineMonitor.unreachable)
                    return "Hors ligne";
                if (!machineMonitor.online)
                    return "Connexion…";
                return root.batteryVisible ? `${machineMonitor.battery.percentage} %` : "";
            }
        }
    }

    SceneGallery {
        active: MachineSettings.ascii
        visible: active
        Layout.fillWidth: true
        Layout.preferredHeight: 78
        name: root.machine.scene ?? MachineSettings.scene
        vitals: root.vitals
    }

    MachineHero {
        visible: root.gauges.length > 0
        Layout.fillWidth: true
        reading: root.read(root.gauges[0] ?? "ram")
    }

    Repeater {
        model: root.gauges.slice(1)
        delegate: MachineGauge {
            required property string modelData
            Layout.fillWidth: true
            reading: root.read(modelData)
        }
    }

    Rectangle {
        visible: root.metrics.includes("disk") && machineMonitor.mounts.length > 0
        Layout.fillWidth: true
        implicitHeight: disks.implicitHeight + 22
        radius: MachineSettings.ascii ? 0 : 10
        border.width: MachineSettings.ascii ? 1 : 0
        border.color: MachineSettings.line
        color: MachineSettings.inset

        ColumnLayout {
            id: disks
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: 11
            }
            spacing: 11

            MachineLabel {
                caps: true
                text: machineMonitor.mounts.length > 1 ? "Disques" : "Disque"
            }
            Repeater {
                model: machineMonitor.mounts.map(root.readMount)
                delegate: MachineGauge {
                    required property var modelData
                    Layout.fillWidth: true
                    caps: false
                    reading: modelData
                }
            }
            MachineLabel {
                visible: machineMonitor.mounts.length === 1 && text !== ""
                Layout.topMargin: -4
                font.pixelSize: 12
                color: MachineSettings.muted
                text: machineMonitor.mounts.length === 1 ? root.readMount(machineMonitor.mounts[0]).details : ""
            }
        }
    }
}
