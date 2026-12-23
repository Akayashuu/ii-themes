import QtQuick

Loader {
    id: root
    required property string module
    required property string outlet
    property var given: ({})
    readonly property url entry: Plugs.urlOf(module, outlet)
    readonly property bool filled: status === Loader.Ready && item.implicitHeight > 0

    onStatusChanged: {
        if (status === Loader.Error)
            console.warn(`[ii-themes] "${module}" is left out of "${outlet}"`);
    }
    Component.onCompleted: {
        plugIn();
        entryChanged.connect(plugIn);
    }

    function plugIn() {
        const properties = {};
        for (const key of Object.keys(given))
            properties[key] = Qt.binding(() => root.given[key]);
        setSource(entry, properties);
    }
}
