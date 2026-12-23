import QtQuick
import qs
import qs.modules.common
import qs.modules.kit.core
import qs.modules.kit.widgets

UpstreamStyledOverlayWidget {
    id: root
    readonly property Item column: contentItem.parent?.parent ?? null
    readonly property Item titleBar: column?.children[0] ?? null
    readonly property Item frame: column?.parent ?? null
    readonly property bool dressed: Surfaces.themed("widgets") && frame?.border !== undefined
    readonly property bool flush: dressed && Style.panelForm === "strip"

    radius: !dressed ? Appearance.rounding.windowRounding : flush || Style.pixelated ? 0 : Style.skin.radius
    padding: flush ? 3 : 6
    contentRadius: Math.max(0, radius - padding)

    Binding {
        when: root.dressed
        target: root.frame
        property: "color"
        value: "transparent"
    }
    Binding {
        when: root.dressed
        target: root.frame?.border ?? null
        property: "width"
        value: 0
    }
    Binding {
        when: root.dressed
        target: root.titleBar
        property: "opacity"
        value: 0
    }
    Binding {
        when: root.dressed
        target: root.titleBar
        property: "enabled"
        value: false
    }

    Loader {
        z: -1
        active: root.dressed && GlobalStates.overlayOpen
        anchors.fill: parent
        anchors.margins: root.resizeMargin
        sourceComponent: WidgetFrame {
            hollow: !root.fancyBorders
            crest: root.titleBar.height
        }
    }
    Loader {
        z: 1
        active: root.dressed && GlobalStates.overlayOpen
        x: root.resizeMargin
        y: root.resizeMargin
        width: parent.width - x * 2
        height: root.titleBar?.height ?? 0
        sourceComponent: WidgetTitle {
            widget: root
        }
    }
}
