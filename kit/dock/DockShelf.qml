import QtQuick
import qs
import qs.modules.common
import qs.modules.ii.dock
import qs.modules.kit.bar
import qs.modules.kit.core

Item {
    id: root
    property bool pinned: false
    readonly property alias wanted: apps.requestDockShow
    readonly property string form: Style.panelForm
    readonly property bool moored: form === "horizon" || form === "strip"
    readonly property real breadth: form === "strip" ? width : span
    readonly property real screen: form === "capsule" ? 96 : 0
    readonly property real prow: screen > 0 ? screen + 18 : 0
    readonly property real span: dockRow.implicitWidth + dockRow.padding * 2 + prow

    signal pinRequested()

    implicitHeight: Config.options.dock.height

    QtObject {
        id: dockVisualBackground
        readonly property real margin: 0
    }

    DockGround {
        anchors.fill: parent
        inset: (root.width - root.span) / 2
        screen: root.screen
        berths: [keep, apps, everything].map(item => {
            const from = dockRow.x + item.x;
            return { from: from - dockRow.padding, to: from + item.width + dockRow.padding };
        })
    }

    Row {
        id: dockRow
        readonly property real padding: root.form === "horizon" || root.form === "strip" ? 8 : 10
        x: (root.width - root.span) / 2 + padding + root.prow
        height: parent.height
        spacing: ({ islands: padding * 2 + 6, capsule: padding * 2 })[root.form] ?? 8

        BarButton {
            id: keep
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
            id: everything
            anchors.verticalCenter: parent.verticalCenter
            width: 40
            height: 40
            icon: "apps"
            iconSize: 26
            onClicked: GlobalStates.overviewOpen = !GlobalStates.overviewOpen
        }
    }
}
