pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    readonly property var manifests: JSON.parse(index.text() || "{}")
    readonly property var names: Object.keys(manifests)
    readonly property var outlets: gathered("outlets")
    readonly property var surfaces: gathered("surfaces")

    function gathered(key) {
        return Object.assign({}, ...names.map(name => manifests[name][key]));
    }

    function titleOf(name) {
        return Lang.tr(manifests[name]?.title ?? name);
    }

    function iconOf(name) {
        return manifests[name]?.icon ?? "";
    }

    function layoutOf(name) {
        return manifests[name]?.layout ?? "machines";
    }

    function plugsOf(name) {
        return manifests[name]?.plugs ?? {};
    }

    function dressesFor(slot) {
        return Object.values(manifests).find(manifest => manifest.slots[slot])?.dresses ?? {};
    }

    function urlOf(file) {
        return Qt.resolvedUrl(`../${file}`);
    }

    FileView {
        id: index
        path: Quickshell.shellPath("modules/kit/modules.json")
        blockLoading: true
    }
}
