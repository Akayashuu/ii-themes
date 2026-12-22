import QtQuick
import qs.modules.kit.sidebar

UpstreamAndroidQuickToggleButton {
    id: root

    Binding {
        when: Drawer.themed && root.background !== null
        target: root.background
        property: "opacity"
        value: 0
    }

    Binding {
        when: Drawer.themed && root.contentItem !== null
        target: root.contentItem
        property: "opacity"
        value: 0
    }

    Loader {
        anchors.fill: parent
        active: Drawer.themed
        sourceComponent: SideTile {
            place: root.buttonIndex
            icon: root.buttonIcon
            name: root.name
            status: root.statusText
            lit: root.toggled
            wide: root.expandedSize
            split: root.expandedSize && Boolean(root.altAction)
            available: root.available || root.editMode
            hovered: root.hovered || root.mouseArea.containsMouse
            pressed: root.down
        }
    }
}
