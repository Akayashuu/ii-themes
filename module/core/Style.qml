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
    property string surprise: ""
    property int openPopups: 0
    property Theme theme: standard
    readonly property var loaded: ({})

    readonly property Component scene: theme.scene
    readonly property bool pixelated: theme.pixelated
    readonly property bool panoramic: theme.panoramic
    readonly property Skin skin: theme.skin
    readonly property bool vertical: Config.options.bar.vertical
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
        if (theme.family)
            return theme.family;
        if (pixelated)
            return Appearance.font.family.monospace;
        return dmSans.status === FontLoader.Ready ? dmSans.name : Appearance.font.family.main;
    }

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

    function drawSurprise() {
        const candidates = [];
        for (let index = 0; index < files.count; index++) {
            const base = files.get(index, "fileBaseName");
            candidates.push(base[0].toLowerCase() + base.slice(1));
        }
        const others = candidates.filter(candidate => candidate !== surprise);
        while (others.length > 0) {
            const [drawn] = others.splice(Math.floor(Math.random() * others.length), 1);
            if (load(drawn)?.scene) {
                surprise = drawn;
                return;
            }
        }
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

    Theme {
        id: standard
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
        onStatusChanged: {
            if (status === FolderListModel.Ready && root.surprise === "")
                root.drawSurprise();
        }
    }

    FontLoader {
        id: dmSans
        source: "../../../assets/fonts/DMSans.ttf"
    }
}
