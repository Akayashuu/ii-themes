import QtQuick
import Quickshell.Widgets
import qs
import qs.modules.common
import qs.modules.ii.dock
import qs.modules.kit.bar
import qs.modules.kit.core
import qs.modules.kit.wallpaper

ClippingRectangle {
    id: root
    property bool pinned: false
    readonly property alias wanted: apps.requestDockShow

    signal pinRequested()

    implicitWidth: dockRow.implicitWidth + dockRow.padding * 2
    implicitHeight: Config.options.dock.height
    radius: Style.skin.radius
    color: Style.barGround
    border.width: 1
    border.color: Style.skin.edge

    QtObject {
        id: dockVisualBackground
        readonly property real margin: 0
    }

    Strand {
        anchors.fill: parent
        grain: 3
        footing: 14
        vitals: Climate.vitals
    }
    Rectangle {
        anchors.fill: parent
        color: Qt.alpha(Style.barGround, 0.5)
    }

    Row {
        id: dockRow
        readonly property real padding: 8
        x: padding
        height: parent.height
        spacing: 8

        BarButton {
            anchors.verticalCenter: parent.verticalCenter
            width: 32
            height: 32
            icon: "keep"
            ink: root.pinned ? Style.skin.glow : Style.barSoft
            onClicked: root.pinRequested()
        }
        DockApps {
            id: apps
            height: parent.height
            buttonPadding: 0
        }
        BarButton {
            anchors.verticalCenter: parent.verticalCenter
            width: 40
            height: 40
            icon: "apps"
            iconSize: 26
            onClicked: GlobalStates.overviewOpen = !GlobalStates.overviewOpen
        }
    }
}
