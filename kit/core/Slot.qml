import QtQuick

Item {
    id: root
    required property string name
    property Component fallback: null
    property var given: ({})
    property bool shaped: false
    readonly property Component override: shaped && Style.reshaped ? null : Style.component(name)
    readonly property bool overridden: override !== null
    property Item shown: null
    property bool ready: false
    property bool refreshing: false
    property bool outdated: false

    implicitWidth: shown?.implicitWidth ?? 0
    implicitHeight: shown?.implicitHeight ?? 0

    onOverrideChanged: refresh()
    onFallbackChanged: refresh()
    Component.onCompleted: {
        ready = true;
        refresh();
    }

    function instantiate(component) {
        if (!component)
            return null;
        const properties = {};
        for (const key of Object.keys(given))
            properties[key] = Qt.binding(() => root.given[key]);
        const created = component.createObject(root, properties);
        if (created)
            created.anchors.fill = root;
        else
            console.warn(`[ii-themes] slot "${name}" ignored:`, component.errorString());
        return created;
    }

    function refresh() {
        outdated = true;
        if (!ready || refreshing)
            return;
        refreshing = true;
        while (outdated) {
            outdated = false;
            const previous = shown;
            shown = instantiate(override) ?? instantiate(fallback);
            if (previous)
                dismiss(previous);
        }
        refreshing = false;
    }

    function dismiss(item) {
        item.parent = null;
        item.destroy();
    }
}
