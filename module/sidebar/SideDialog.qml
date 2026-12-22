import QtQuick

Loader {
    id: root
    property bool shown: false

    anchors.fill: parent
    active: false
    onShownChanged: {
        if (!shown)
            return;
        active = true;
        item.show = true;
        item.forceActiveFocus();
    }

    Connections {
        target: root.item
        function onDismiss() {
            root.item.show = false;
            root.shown = false;
        }
        function onVisibleChanged() {
            if (!root.item.visible && !root.shown)
                root.active = false;
        }
    }
}
