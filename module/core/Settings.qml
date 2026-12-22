pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property bool invalid: false
    property bool ready: false
    property var values: defaults

    readonly property var defaults: ({
        theme: "promethee",
        random: { themes: [], every: "popup" },
        accent: "",
        bar: ["promethee", "crypto"],
        barLook: "theme",
        barWidth: 64,
        sidebar: "theme",
        wallpaper: "theme",
        overview: "theme",
        launcher: false,
        modules: {},
        animations: true,
        layout: "columns",
        refreshSeconds: 3,
        metrics: ["ram", "swap", "cpu", "disk"],
        fields: ["used", "total", "free", "percent"],
        warnings: { ram: 95, swap: 85, disk: 90, cpu: 90 },
        machines: [{ name: "Local", icon: "desktop_windows" }]
    })

    function option(module, key) {
        return values.modules?.[module]?.[key] ?? "";
    }

    function parse(text) {
        try {
            const parsed = JSON.parse(text);
            const warnings = Object.assign({}, defaults.warnings, parsed.warnings);
            const random = Object.assign({}, defaults.random, parsed.random);
            random.themes = [].concat(random.themes ?? []).filter(name => typeof name === "string");
            values = Object.assign({}, defaults, parsed, { warnings, random });
            invalid = false;
        } catch (error) {
            console.warn("[ii-machines] invalid config:", error);
            invalid = true;
        }
    }

    FileView {
        path: `${Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config"}/ii-machines/config.json`
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            root.parse(text());
            root.ready = true;
        }
        onLoadFailed: root.ready = true
    }
}
