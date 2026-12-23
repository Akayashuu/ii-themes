pragma Singleton

import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import qs.modules.common
import qs.modules.kit.themes

Singleton {
    id: root
    readonly property bool random: Settings.values.theme === "random"
    readonly property string name: random ? surprise : Settings.values.theme
    readonly property var lottery: Settings.values.random
    readonly property var names: Array.from({ length: files.count }, (_, index) => files.get(index, "fileBaseName")).map(base => base[0].toLowerCase() + base.slice(1))
    readonly property bool steady: lottery.every === "hour" || lottery.every === "day"
    readonly property string drawRules: random ? JSON.stringify(lottery) : ""
    property string surprise: ""
    property int openPopups: 0
    property Theme theme: standard
    readonly property var loaded: ({})

    readonly property Component scene: theme.scene
    readonly property bool pixelated: theme.pixelated
    readonly property bool panoramic: theme.panoramic
    readonly property Skin skin: theme.skin
    readonly property bool vertical: Config.options.bar.vertical
    readonly property bool dressed: vertical && Settings.values.barLook !== "ii"
    readonly property color barGround: Qt.tint(card, skin.plate)
    readonly property color barInk: dressed ? skin.ink : Appearance.colors.colOnLayer1
    readonly property color barGlow: dressed ? skin.glow : Appearance.m3colors.m3primary
    readonly property color barDim: dressed ? skin.dim : Appearance.colors.colOnSurfaceVariant
    readonly property color barSoft: dressed ? Qt.tint(barGround, Qt.alpha(skin.ink, 0.74)) : Appearance.colors.colOnSurfaceVariant
    property bool roomy: false
    readonly property int bodySize: roomy ? 16 : 13
    readonly property int actionSize: roomy ? 15 : 12
    readonly property int noteSize: roomy ? 14 : 11
    readonly property int controlHeight: roomy ? 38 : 30
    readonly property color footing: roomy ? Qt.tint(barGround, Qt.alpha(skin.ink, 0.07)) : barGround
    readonly property color noteInk: roomy ? Qt.tint(barGround, Qt.alpha(skin.ink, 0.78)) : skin.dim
    readonly property bool animated: Settings.values.animations !== false
    readonly property real radius: pixelated ? 0 : Appearance.rounding.small
    readonly property color card: theme.card
    readonly property color inset: theme.inset
    readonly property color band: theme.band
    readonly property color track: theme.track
    readonly property color line: theme.line
    readonly property color text: theme.text
    readonly property color muted: theme.muted
    readonly property color neutral: theme.neutral
    readonly property color faint: theme.faint
    readonly property color alert: theme.alert
    readonly property color positive: theme.positive
    readonly property color accent: Settings.values.accent || theme.accent
    readonly property string family: {
        if (roomy)
            return Config.options.appearance.fonts.main;
        if (theme.family)
            return theme.family;
        if (pixelated)
            return Appearance.font.family.monospace;
        return dmSans.status === FontLoader.Ready ? dmSans.name : Appearance.font.family.main;
    }

    onDrawRulesChanged: refreshSurprise()
    onNamesChanged: refreshSurprise()
    onNameChanged: theme = load(name) ?? standard
    Component.onCompleted: theme = load(name) ?? standard

    function load(name) {
        if (!/^\w+$/.test(name))
            return null;
        if (loaded[name] === undefined)
            loaded[name] = instantiate(name);
        return loaded[name];
    }

    function instantiate(name) {
        const file = name[0].toUpperCase() + name.slice(1);
        const component = Qt.createComponent(Qt.resolvedUrl(`../themes/${file}.qml`), Component.PreferSynchronous);
        const created = component.status === Component.Ready ? component.createObject(root) : null;
        if (!created)
            console.warn(`[ii-machines] theme "${name}" ignored:`, component.errorString());
        return created;
    }

    function sceneOf(name) {
        return load(name === "sea" ? "ascii" : name)?.scene ?? null;
    }

    function trendColor(trend) {
        return trend === "up" ? positive : trend === "down" ? alert : muted;
    }

    function candidates() {
        const wished = lottery.themes.filter(name => load(name) !== null);
        return wished.length > 0 ? wished : names;
    }

    function luck() {
        if (!steady)
            return Math.random();
        const stamp = Qt.formatDateTime(new Date(), lottery.every === "day" ? "yyyyMMdd" : "yyyyMMddhh");
        const wave = Math.sin(Number(stamp) % 99991 * 12.9898) * 43758.5453;
        return wave - Math.floor(wave);
    }

    function refreshSurprise() {
        if (random && openPopups === 0 && files.status === FolderListModel.Ready)
            drawSurprise();
    }

    function drawSurprise() {
        const pool = candidates().filter(name => steady || name !== surprise);
        const chance = luck();
        while (pool.length > 0) {
            const [drawn] = pool.splice(Math.floor(chance * pool.length), 1);
            if (lottery.themes.includes(drawn) || isAnimated(load(drawn))) {
                surprise = drawn;
                return;
            }
        }
    }

    function isAnimated(candidate) {
        return candidate !== null && (candidate.scene !== null || candidate.panoramic);
    }

    function popupOpened() {
        openPopups++;
        nextSurprise.stop();
    }

    function popupClosed() {
        openPopups--;
        if (random && openPopups === 0)
            nextSurprise.restart();
    }

    Binding {
        when: root.dressed
        target: Appearance.sizes
        property: "baseVerticalBarWidth"
        value: Math.max(56, Math.min(96, Settings.values.barWidth))
    }

    Theme {
        id: standard
    }

    SystemClock {
        enabled: root.random && root.steady
        precision: SystemClock.Hours
        onHoursChanged: root.refreshSurprise()
    }

    Timer {
        id: nextSurprise
        interval: 700
        onTriggered: root.drawSurprise()
    }

    FolderListModel {
        id: files
        folder: Qt.resolvedUrl("../themes")
        nameFilters: ["*.qml"]
        showDirs: false
        onStatusChanged: root.refreshSurprise()
    }

    FontLoader {
        id: dmSans
        source: "../../../assets/fonts/DMSans.ttf"
    }
}
