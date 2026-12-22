import QtQuick
import Quickshell
import qs.modules.kit.core

Scope {
    id: root
    required property var spec
    property bool active: true

    readonly property var settings: Settings.values
    readonly property var metrics: spec.metrics ?? settings.metrics
    readonly property var fields: spec.fields ?? settings.fields
    readonly property var gauges: metrics.filter(metric => metric !== "disk" && (metric !== "swap" || !monitor.online || monitor.swap?.total > 0))
    readonly property bool batteryVisible: monitor.online && monitor.battery !== null && spec.battery !== false
    readonly property alias online: monitor.online
    readonly property alias unreachable: monitor.unreachable
    readonly property alias battery: monitor.battery
    readonly property string name: spec.name ?? spec.host ?? "Machine"
    readonly property string icon: spec.icon ?? "dns"
    readonly property var ram: read("ram")
    readonly property var swap: read("swap")
    readonly property var cpu: read("cpu")
    readonly property var disks: metrics.includes("disk") ? monitor.mounts.map(readMount) : []
    readonly property string status: {
        if (unreachable)
            return "Hors ligne";
        if (!online)
            return "Connexion…";
        return batteryVisible ? `${battery.percentage} %` : "";
    }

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
        if (!monitor.online || !storage)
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
        const known = monitor.online && monitor.cpuUsage >= 0;
        const percentage = Math.round(monitor.cpuUsage * 100);
        return Object.assign({
            ratio: known ? monitor.cpuUsage : 0,
            warning: known && percentage >= settings.warnings.cpu,
            summary: known ? `${percentage} %` : "--",
            details: "",
            headline: { value: known ? String(percentage) : "--", unit: known ? "%" : "" }
        }, presentations.cpu);
    }

    function read(metric) {
        if (metric === "cpu")
            return readCpu();
        return readStorage(monitor[metric], metric, presentations[metric] ?? { icon: "help", label: metric, caption: metric }, 1);
    }

    readonly property var vitals: ({
        awake: monitor.online,
        asleep: monitor.unreachable,
        level: monitor.ram?.total > 0 ? monitor.ram.used / monitor.ram.total : 0.4,
        agitation: Math.max(0, monitor.cpuUsage),
        stormy: ram.warning
    })

    MachineMonitor {
        id: monitor
        host: root.spec.host ?? ""
        disks: root.metrics.includes("disk") ? [].concat(root.spec.disks ?? "auto") : []
        refreshSeconds: Math.max(1, root.settings.refreshSeconds)
        active: root.active
    }
}
