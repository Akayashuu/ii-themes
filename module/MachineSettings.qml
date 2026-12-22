pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.modules.common

Singleton {
    id: root
    property bool invalid: false
    property var values: defaults

    readonly property var defaults: ({
        theme: "promethee",
        accent: "",
        layout: "columns",
        refreshSeconds: 3,
        metrics: ["ram", "swap", "cpu", "disk"],
        fields: ["used", "total", "free", "percent"],
        warnings: { ram: 95, swap: 85, disk: 90, cpu: 90 },
        machines: [{ name: "Local", icon: "desktop_windows" }]
    })

    readonly property bool followsShell: values.theme === "shell"
    readonly property color card: followsShell ? Appearance.m3colors.m3surfaceContainer : "#262626"
    readonly property color inset: followsShell ? Appearance.m3colors.m3surfaceContainerHighest : "#303030"
    readonly property color track: followsShell ? Appearance.colors.colOutlineVariant : "#3d3d3d"
    readonly property color line: followsShell ? Appearance.colors.colOutlineVariant : Qt.rgba(1, 1, 1, 0.07)
    readonly property color text: followsShell ? Appearance.m3colors.m3onSurface : "#f2f2f2"
    readonly property color muted: followsShell ? Appearance.m3colors.m3onSurfaceVariant : "#9a9a9a"
    readonly property color neutral: followsShell ? Appearance.m3colors.m3secondary : "#a8a8a8"
    readonly property color alert: followsShell ? Appearance.m3colors.m3error : "#ff6470"
    readonly property color accent: values.accent || (followsShell ? Appearance.m3colors.m3primary : "#df633a")
    readonly property string family: !followsShell && dmSans.status === FontLoader.Ready ? dmSans.name : Appearance.font.family.main

    function parse(text) {
        try {
            const parsed = JSON.parse(text);
            const warnings = Object.assign({}, defaults.warnings, parsed.warnings);
            values = Object.assign({}, defaults, parsed, { warnings });
            invalid = false;
        } catch (error) {
            console.warn("[ii-machines] invalid config:", error);
            invalid = true;
        }
    }

    FontLoader {
        id: dmSans
        source: "../../../assets/fonts/DMSans.ttf"
    }

    FileView {
        path: `${Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config"}/ii-machines/config.json`
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.parse(text())
    }
}
