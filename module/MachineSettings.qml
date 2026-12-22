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
        ascii: pixelated("sea", "#0a0e14", "#55c2f0", "#dbe5ef"),
        space: pixelated("space", "#0b0a18", "#9b8cff", "#e6e3f7"),
        campfire: pixelated("campfire", "#14100d", "#ff9a3c", "#f3e6d8"),
        city: pixelated("city", "#120d1f", "#c084ff", "#f0e6fa"),
        matrix: pixelated("matrix", "#060b07", "#3ddc6a", "#d3f5da"),
        claude: pixelated("claude", "#1f1e1b", "#d97757", "#f0eee6"),
        gpt: pixelated("gpt", "#0d0d0d", "#19c37d", "#ececec"),
        mistral: pixelated("mistral", "#170f0a", "#ff8205", "#fff0c3"),
        gemini: pixelated("gemini", "#0e1118", "#6c9bff", "#e3e8f4"),
        grok: pixelated("grok", "#050505", "#e8e8e8", "#f5f5f5"),
        llama: pixelated("llama", "#10141f", "#6fa8ff", "#e8ecf5"),
        deepseek: pixelated("deepseek", "#070d1f", "#5b7cff", "#e2e8ff"),
        france: pixelated("france", "#0a0f22", "#6f8dff", "#f3f4fa"),
        bretagne: pixelated("bretagne", "#0d1114", "#8fc7c9", "#f2f4f4"),
        japan: pixelated("japan", "#17111a", "#ff9ebb", "#f9ecf1"),
        noel: pixelated("noel", "#0b1512", "#4fc47f", "#f3f7f2"),
        tux: pixelated("tux", "#0a1018", "#5fe0c0", "#eaf2f7"),
        tetris: pixelated("tetris", "#0c0c14", "#b36bff", "#ebe9f5"),
        snake: pixelated("snake", "#0d1208", "#a4d13f", "#e9f2d8"),
        invaders: pixelated("invaders", "#08080c", "#6dff8a", "#eaf5ec"),
        pong: pixelated("pong", "#0a0a0a", "#f0f0f0", "#f0f0f0"),
        rainbow: pixelated("rainbow", "#0b1230", "#ff8ad1", "#eef0ff"),
        dvd: pixelated("dvd", "#08080a", "#4fd1ff", "#ececf0"),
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

    readonly property var animatedThemes: Object.keys(palettes).filter(name => palettes[name].scene)
    property string surprise: "ascii"
    readonly property string theme: values.theme === "random" ? surprise : values.theme
    readonly property var palette: palettes[theme] ?? palettes.promethee
    readonly property string scene: palette.scene ?? ""
    readonly property bool ascii: scene !== ""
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
        if (theme === "shell" || dmSans.status !== FontLoader.Ready)
            return Appearance.font.family.main;
        return dmSans.name;
    }

    function blend(base, tone, strength) {
        const from = Qt.color(base);
        const to = Qt.color(tone);
        return Qt.rgba(from.r + (to.r - from.r) * strength, from.g + (to.g - from.g) * strength, from.b + (to.b - from.b) * strength, 1);
    }

    function pixelated(scene, card, accent, text) {
        const line = blend(card, blend(accent, text, 0.5), 0.2);
        return { scene, card, inset: card, track: line, line, text, muted: blend(card, text, 0.58), neutral: blend(card, text, 0.72), alert: "#ff5f6d", accent };
    }

    function drawSurprise() {
        const others = animatedThemes.filter(name => name !== surprise);
        surprise = others[Math.floor(Math.random() * others.length)];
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
