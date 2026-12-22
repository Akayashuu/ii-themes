import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.modules.common
import qs.modules.common.widgets

LazyLoader {
    id: root
    property Item hoverTarget
    required property string slot
    required property Component panel
    active: root.hoverTarget !== null && root.hoverTarget.containsMouse

    component: PanelWindow {
        id: popupWindow

        readonly property bool vertical: Config.options.bar.vertical
        readonly property bool opposite: Config.options.bar.bottom
        readonly property point centered: root.hoverTarget?.mapToItem(null, (root.hoverTarget.width - implicitWidth) / 2, (root.hoverTarget.height - implicitHeight) / 2) ?? Qt.point(0, 0)

        function clamp(value, room) {
            return Math.max(0, Math.min(value, room));
        }

        Component.onCompleted: Style.popupOpened()
        Component.onDestruction: Style.popupClosed()

        screen: root.hoverTarget?.QsWindow.window?.screen ?? null
        color: "transparent"
        anchors {
            left: !vertical || !opposite
            right: vertical && opposite
            top: vertical || !opposite
            bottom: !vertical && opposite
        }
        margins {
            left: vertical ? Appearance.sizes.verticalBarWidth : clamp(centered.x, (screen?.width ?? 0) - implicitWidth)
            right: Appearance.sizes.verticalBarWidth
            top: vertical ? clamp(centered.y, (screen?.height ?? 0) - implicitHeight) : Appearance.sizes.barHeight
            bottom: Appearance.sizes.barHeight
        }
        implicitWidth: content.implicitWidth + Appearance.sizes.elevationMargin * 2
        implicitHeight: content.implicitHeight + Appearance.sizes.elevationMargin * 2
        exclusionMode: ExclusionMode.Ignore
        exclusiveZone: 0
        mask: Region {
            item: content
        }
        WlrLayershell.namespace: "quickshell:popup"
        WlrLayershell.layer: WlrLayer.Overlay

        StyledRectangularShadow {
            target: content
        }

        Slot {
            id: content
            readonly property real radius: shown?.radius ?? 0
            anchors.fill: parent
            anchors.margins: Appearance.sizes.elevationMargin
            name: root.slot
            fallback: root.panel
        }
    }
}
