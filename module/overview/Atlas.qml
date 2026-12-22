import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs
import qs.services
import qs.modules.common
import qs.modules.kit.core

Item {
    id: root
    required property var screen
    required property Item host
    property bool searching: false
    readonly property var options: Config.options.overview
    readonly property var chart: HyprlandData.monitors.find(monitor => monitor.name === root.screen?.name) ?? null
    readonly property int current: Math.max(1, Math.min(100, Hyprland.monitorFor(screen)?.activeWorkspace?.id ?? chart?.activeWorkspace?.id ?? 1))
    readonly property int capacity: options.rows * options.columns
    readonly property int firstPlace: Math.floor((current - 1) / capacity) * capacity + 1
    readonly property size cell: measure(chart)
    readonly property var dwellers: ToplevelManager.toplevels.values.filter(isHere)
    readonly property var settled: dwellers.map(toplevel => windowOf(toplevel).workspace.id)
    readonly property real lift: host?.y ?? 0
    readonly property size room: Qt.size(QsWindow.window?.width || cell.width / options.scale, QsWindow.window?.height || cell.height / options.scale)
    readonly property var realms: ({ grid, orbit, quest, tubes, skyline, circuit })
    readonly property Component forced: realms[Settings.values.overview] ?? null
    property int source: -1
    property int target: -1

    implicitWidth: room.width
    implicitHeight: room.height - lift

    Component.onCompleted: Style.popupOpened()
    Component.onDestruction: Style.popupClosed()

    function measure(monitor) {
        if (!monitor)
            return Qt.size(400, 225);
        const turned = monitor.transform % 2 === 1;
        const [left, top, right, bottom] = monitor.reserved;
        const across = (turned ? monitor.height : monitor.width) / monitor.scale - left - right;
        const down = (turned ? monitor.width : monitor.height) / monitor.scale - top - bottom;
        return Qt.size(Math.round(across * options.scale), Math.round(down * options.scale));
    }

    function windowOf(toplevel) {
        return HyprlandData.windowByAddress[`0x${toplevel?.HyprlandToplevel?.address}`] ?? null;
    }

    function isHere(toplevel) {
        const place = windowOf(toplevel)?.workspace?.id ?? 0;
        return place >= firstPlace && place < firstPlace + capacity;
    }

    Item {
        id: stage
        parent: root.host
        y: -root.lift
        width: root.room.width
        height: root.room.height
        clip: true
        opacity: 0

        Component.onCompleted: opacity = 1

        Behavior on opacity {
            enabled: Style.animated
            NumberAnimation {
                duration: 110
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: GlobalStates.overviewOpen = false
        }

        WheelHandler {
            property real gathered: 0
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: event => {
                gathered += event.angleDelta.y || event.angleDelta.x;
                const steps = Math.trunc(gathered / 120);
                if (steps === 0)
                    return;
                gathered -= steps * 120;
                (forcedRealm.item ?? chosen.shown)?.wheeled(-steps);
            }
        }

        Slot {
            id: chosen
            anchors.fill: parent
            name: root.forced ? "" : "overview.realm"
            given: ({ atlas: root })
            fallback: root.forced ? null : grid
        }

        Loader {
            id: forcedRealm
            anchors.fill: parent
            active: root.forced !== null
            sourceComponent: root.forced
        }
    }

    Component {
        id: grid
        Lattice {
            atlas: root
        }
    }
    Component {
        id: orbit
        Orbit {
            atlas: root
        }
    }
    Component {
        id: quest
        Quest {
            atlas: root
        }
    }
    Component {
        id: tubes
        Tubes {
            atlas: root
        }
    }
    Component {
        id: skyline
        Skyline {
            atlas: root
        }
    }
    Component {
        id: circuit
        Circuit {
            atlas: root
        }
    }
}
