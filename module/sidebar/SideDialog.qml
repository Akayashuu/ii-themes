import QtQuick

Loader {
    id: root
    property bool shown: false

    anchors.fill: parent
    active: false
    onShownChanged: {
        if (shown) {
            active = true;
            item.show = true;
            item.forceActiveFocus();
        } else if (item) {
            item.show = false;
            retire();
        }
    }

    function retire() {
        if (!shown && !item.visible)
            active = false;
    }

    Connections {
        target: root.item
        function onDismiss() {
            root.shown = false;
        }
        function onVisibleChanged() {
            root.retire();
        }
    }
}
