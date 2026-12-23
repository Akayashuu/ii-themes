pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    readonly property var manifests: JSON.parse(index.text() || "{}")
    readonly property var names: Object.keys(manifests)
    readonly property string unsorted: "Custom"
    readonly property var usualGroups: ["AI", "Space", "Landscapes", "Games", "Retro"]
    readonly property var groups: {
        const found = new Set([].concat(...names.map(groupsOf)));
        const others = [...found].filter(group => group !== unsorted && !usualGroups.includes(group)).sort();
        return [...usualGroups, ...others, unsorted].filter(group => found.has(group));
    }
    readonly property var loaded: ({})

    function groupsOf(name) {
        const groups = manifests[name]?.groups ?? [];
        return groups.length > 0 ? groups : [unsorted];
    }

    function inGroup(group) {
        return names.filter(name => groupsOf(name).includes(group));
    }

    function titleOf(name) {
        return Lang.tr(manifests[name]?.title ?? name);
    }

    function previewOf(name) {
        const preview = manifests[name]?.preview;
        return preview ? urlOf(preview) : "";
    }

    function urlOf(file) {
        return Qt.resolvedUrl(`../themes/${file}`);
    }

    function load(name) {
        if (manifests[name] === undefined)
            return null;
        if (loaded[name] === undefined)
            loaded[name] = instantiate(name);
        return loaded[name];
    }

    function instantiate(name) {
        const component = Qt.createComponent(urlOf(manifests[name].entry), Component.PreferSynchronous);
        const created = component.status === Component.Ready ? component.createObject(root) : null;
        if (!created)
            console.warn(`[ii-themes] theme "${name}" ignored:`, component.errorString());
        return created;
    }

    function lineageOf(theme) {
        const lineage = [];
        let name = names.find(name => loaded[name] === theme);
        while (name && !lineage.includes(name)) {
            lineage.push(name);
            name = manifests[name]?.parent;
        }
        return lineage;
    }

    function sceneOf(name) {
        return load(name === "sea" ? "ascii" : name)?.scene ?? null;
    }

    function isAnimated(name) {
        const theme = load(name);
        return theme !== null && (theme.scene !== null || theme.panoramic);
    }

    FileView {
        id: index
        path: Quickshell.shellPath("modules/kit/themes.json")
        blockLoading: true
    }
}
