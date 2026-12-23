pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    readonly property var manifests: JSON.parse(index.text() || "{}")

    readonly property var surfaces: Object.values(manifests).reduce((known, manifest) => Object.assign(known, manifest.surfaces), {})

    function layoutOf(name) {
        return manifests[name]?.layout ?? "machines";
    }

    function widgetOf(name) {
        const widget = manifests[name]?.widget;
        return widget ? Qt.resolvedUrl(`../${widget}`) : "";
    }

    FileView {
        id: index
        path: Quickshell.shellPath("modules/kit/modules.json")
        blockLoading: true
    }
}
