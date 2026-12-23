pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property bool invalid: false
    property bool ready: false
    property var values: defaults
    property string written: "{}"
    property var pending: ({})
    readonly property string folder: `${Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config"}/ii-themes`
    readonly property alias path: file.path

    readonly property var defaults: ({
        theme: "promethee",
        random: { themes: [], every: "popup" },
        accent: "",
        bar: null,
        barLook: "theme",
        panelLook: "theme",
        barWidth: 64,
        sidebar: "theme",
        wallpaper: "theme",
        overview: "theme",
        settings: "theme",
        surfaces: {},
        launcher: false,
        modules: {},
        animations: true,
        layout: "columns",
        refreshSeconds: 3,
        metrics: ["ram", "swap", "cpu", "disk"],
        fields: ["used", "total", "free", "percent"],
        warnings: { ram: 95, swap: 85, disk: 90, cpu: 90 },
        machines: [{ icon: "desktop_windows" }]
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
            console.warn("[ii-themes] invalid config:", error);
            invalid = true;
        }
    }

    function isGroup(value) {
        return value !== null && typeof value === "object" && !Array.isArray(value);
    }

    function merged(base, patch) {
        const result = Object.assign({}, base);
        for (const [key, value] of Object.entries(patch))
            result[key] = isGroup(value) && isGroup(result[key]) ? merged(result[key], value) : value;
        return result;
    }

    function save(patch) {
        if (!ready || invalid)
            return;
        pending = merged(pending, patch);
        parse(JSON.stringify(merged(JSON.parse(written), pending)));
        delayedWrite.restart();
    }

    function flush() {
        delayedWrite.stop();
        if (invalid || Object.keys(pending).length === 0)
            return;
        written = JSON.stringify(merged(JSON.parse(written), pending), null, 2) + "\n";
        pending = {};
        file.setText(written);
    }

    function receive(text) {
        parse(text);
        if (invalid)
            return;
        written = text;
        if (Object.keys(pending).length > 0)
            parse(JSON.stringify(merged(JSON.parse(written), pending)));
    }

    Timer {
        id: delayedWrite
        interval: 200
        onTriggered: root.flush()
    }

    FileView {
        id: file
        blockWrites: true
        path: `${root.folder}/config.json`
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            root.receive(text());
            root.ready = true;
        }
        onLoadFailed: root.ready = true
    }
}
