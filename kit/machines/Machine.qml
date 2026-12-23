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
    readonly property string name: spec.name || spec.host || Lang.tr("Local")
    readonly property string icon: spec.icon ?? "dns"
    readonly property var ram: read("ram")
    readonly property var swap: read("swap")
    readonly property var cpu: read("cpu")
    readonly property var disks: metrics.includes("disk") ? monitor.mounts.map(readMount) : []
    readonly property string status: {
        if (unreachable)
            return Lang.tr("Offline");
        if (!online)
            return Lang.tr("Connecting…");
        return batteryVisible ? Lang.percent(battery.percentage) : "";
    }

    readonly property var presentations: ({
        ram: { metric: "ram", icon: "memory", label: "RAM", subject: Lang.tr("of RAM") },
        swap: { metric: "swap", icon: "swap_horiz", label: "Swap", subject: Lang.tr("of swap") },
        cpu: { metric: "cpu", icon: "bolt", label: "CPU", subject: Lang.tr("of CPU load") }
    })

    readonly property var wordings: ({
        used: quantity => Lang.tr("%1 used", quantity),
        free: quantity => Lang.tr("%1 free", quantity),
        total: quantity => Lang.tr("%1 in total", quantity)
    })
    readonly property string gigabytes: Lang.tr("GB")

    function amount(storage, field, decimals) {
        if (field === "percent")
            return { value: String(Math.round(storage.ratio * 100)), unit: "%" };
        return { value: ((storage[field] ?? 0) / (1024 * 1024)).toFixed(decimals), unit: gigabytes };
    }

    function spell(amount) {
        return amount.unit === "%" ? Lang.percent(amount.value) : `${amount.value} ${amount.unit}`;
    }

    function phrase(storage, field, decimals) {
        const quantity = spell(amount(storage, field, decimals));
        const worded = wordings[field];
        return worded ? worded(quantity) : quantity;
    }

    function figuresOf(storage, decimals) {
        if (fields.includes("used") && fields.includes("total"))
            return [amount(storage, "used", decimals).value, amount(storage, "total", decimals).value];
        const leading = amount(storage, fields[0] ?? "used", decimals);
        return [leading.unit === "%" ? spell(leading) : leading.value];
    }

    function summarize(figures) {
        const joined = figures.join(" / ");
        return Number.isNaN(Number(figures[0])) ? joined : `${joined} ${gigabytes}`;
    }

    function present(presentation, reading) {
        const caption = [presentation.subject, reading.share].filter(part => part).join(" ");
        return Object.assign({ caption }, presentation, reading);
    }

    function silence(presentation) {
        return present(presentation, { ratio: 0, warning: false, summary: "--", figures: ["--"], share: "", details: "", headline: { value: "--", unit: "" } });
    }

    function readStorage(storage, metric, presentation, decimals) {
        if (!monitor.online || !storage)
            return silence(presentation);
        const measured = Object.assign({ ratio: storage.total > 0 ? storage.used / storage.total : 0 }, storage);
        const [leading, ...secondary] = fields;
        const figures = figuresOf(measured, decimals);
        return present(presentation, {
            ratio: measured.ratio,
            warning: measured.ratio * 100 >= settings.warnings[metric],
            summary: summarize(figures),
            figures,
            share: secondary.includes("total") ? Lang.tr("/ %1", spell(amount(measured, "total", decimals))) : "",
            details: secondary.filter(field => field !== "total").map(field => phrase(measured, field, decimals)).join("  •  "),
            headline: amount(measured, leading ?? "used", decimals)
        });
    }

    function readMount(mount) {
        return readStorage(mount, "disk", { metric: "disk", icon: "hard_drive", label: mount.mount, subject: "" }, 0);
    }

    function readCpu() {
        if (!monitor.online || monitor.cpuUsage < 0)
            return silence(presentations.cpu);
        const percentage = Math.round(monitor.cpuUsage * 100);
        const summary = Lang.percent(percentage);
        return present(presentations.cpu, {
            ratio: monitor.cpuUsage,
            warning: percentage >= settings.warnings.cpu,
            summary,
            figures: [summary],
            share: "",
            details: "",
            headline: { value: String(percentage), unit: "%" }
        });
    }

    function read(metric) {
        if (metric === "cpu")
            return readCpu();
        return readStorage(monitor[metric], metric, presentations[metric] ?? { metric, icon: "help", label: metric, subject: metric }, 1);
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
