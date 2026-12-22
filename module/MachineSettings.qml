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
        animations: true,
        layout: "columns",
        refreshSeconds: 3,
        metrics: ["ram", "swap", "cpu", "disk"],
        fields: ["used", "total", "free", "percent"],
        warnings: { ram: 95, swap: 85, disk: 90, cpu: 90 },
        machines: [{ name: "Local", icon: "desktop_windows" }]
    })

    readonly property var palettes: ({
        promethee: {
            card: "#262626",
            inset: "#303030",
            track: "#3d3d3d",
            line: Qt.rgba(1, 1, 1, 0.07),
            text: "#f2f2f2",
            muted: "#9a9a9a",
            neutral: "#a8a8a8",
            alert: "#ff6470",
            accent: "#df633a"
        },
        ascii: {
            card: "#0a0e14",
            inset: "#0a0e14",
            track: "#2c3846",
            line: "#2c3846",
            text: "#dbe5ef",
            muted: "#8494a6",
            neutral: "#9fb3c8",
            alert: "#ff6470",
            accent: "#55c2f0"
        },
        shell: {
            card: Appearance.m3colors.m3surfaceContainer,
            inset: Appearance.m3colors.m3surfaceContainerHighest,
            track: Appearance.colors.colOutlineVariant,
            line: Appearance.colors.colOutlineVariant,
            text: Appearance.m3colors.m3onSurface,
            muted: Appearance.m3colors.m3onSurfaceVariant,
            neutral: Appearance.m3colors.m3secondary,
            alert: Appearance.m3colors.m3error,
            accent: Appearance.m3colors.m3primary
        }
    })

    readonly property var palette: palettes[values.theme] ?? palettes.promethee
    readonly property bool ascii: values.theme === "ascii"
    readonly property bool animated: values.animations !== false
    readonly property color card: palette.card
    readonly property color inset: palette.inset
    readonly property color track: palette.track
    readonly property color line: palette.line
    readonly property color text: palette.text
    readonly property color muted: palette.muted
    readonly property color neutral: palette.neutral
    readonly property color alert: palette.alert
    readonly property color accent: values.accent || palette.accent
    readonly property string family: {
        if (ascii)
            return Appearance.font.family.monospace;
        if (values.theme === "shell" || dmSans.status !== FontLoader.Ready)
            return Appearance.font.family.main;
        return dmSans.name;
    }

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
