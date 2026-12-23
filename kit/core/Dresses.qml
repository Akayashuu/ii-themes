pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root
    readonly property var loaded: ({})

    function component(lineage, slot) {
        const dresses = Modules.dressesFor(slot);
        for (const theme of lineage) {
            const drawing = dresses[theme] ? load(dresses[theme])?.component(slot) : null;
            if (drawing)
                return drawing;
        }
        return null;
    }

    function load(file) {
        if (loaded[file] === undefined)
            loaded[file] = instantiate(file);
        return loaded[file];
    }

    function instantiate(file) {
        const component = Qt.createComponent(Modules.urlOf(file), Component.PreferSynchronous);
        const created = component.status === Component.Ready ? component.createObject(root) : null;
        if (!created)
            console.warn(`[ii-themes] dress "${file}" ignored:`, component.errorString());
        return created;
    }
}
