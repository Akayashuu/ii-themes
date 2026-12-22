import QtQuick
import Quickshell
import Quickshell.Widgets
import qs
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.bar
import qs.modules.ii.verticalBar
import qs.modules.kit.core
import qs.services

ClippingRectangle {
    id: root
    readonly property bool floating: Config.options.bar.cornerStyle === 1
    readonly property int margin: 6
    readonly property int breath: 4
    readonly property var vitals: ({
        awake: true,
        asleep: false,
        stormy: ResourceUsage.memoryUsedPercentage * 100 >= Config.options.bar.resources.memoryWarningThreshold,
        level: Math.round(ResourceUsage.memoryUsedPercentage * 40) / 40,
        agitation: Math.round(ResourceUsage.cpuUsage * 20) / 20
    })
    readonly property var windows: [
        { y: top.y + top.height + margin, height: middle.y - top.y - top.height - margin * 2 },
        { y: middle.y + middle.height + margin, height: bottom.y - middle.y - middle.height - margin * 2 }
    ]

    anchors.fill: parent
    anchors.margins: floating ? Appearance.sizes.hyprlandGapsOut : 0
    radius: floating ? Appearance.rounding.windowRounding : 0
    color: Config.options.bar.showBackground ? Style.barGround : "transparent"

    Slot {
        anchors.fill: parent
        visible: Config.options.bar.showBackground
        name: "bar.world"
        fallback: BarEmbers {}
        given: ({ vitals: root.vitals, windows: root.windows })
    }
    BarVeil {
        width: parent.width
        height: top.y + top.height + root.margin
        above: false
    }
    BarVeil {
        y: middle.y - root.margin
        width: parent.width
        height: middle.height + root.margin * 2
    }
    BarVeil {
        y: bottom.y - root.margin
        width: parent.width
        height: parent.height - y
        below: false
    }

    Rectangle {
        anchors.right: Config.options.bar.bottom ? undefined : parent.right
        visible: !root.floating && Config.options.bar.showBackground
        width: 1
        height: parent.height
        color: Qt.alpha(Style.skin.ink, 0.12)
    }

    FocusedScrollMouseArea {
        width: parent.width
        height: middle.y
        acceptedButtons: Qt.NoButton
        onScrollDown: Brightness.decreaseBrightness()
        onScrollUp: Brightness.increaseBrightness()
        onMovedAway: GlobalStates.osdBrightnessOpen = false
    }

    FocusedScrollMouseArea {
        y: middle.y + middle.height
        width: parent.width
        height: parent.height - y
        onScrollDown: Audio.decrementVolume()
        onScrollUp: Audio.incrementVolume()
        onMovedAway: GlobalStates.osdVolumeOpen = false
        onPressed: GlobalStates.sidebarRightOpen = !GlobalStates.sidebarRightOpen
    }

    Column {
        id: top
        y: root.margin
        width: parent.width
        spacing: root.breath

        Loader {
            anchors.horizontalCenter: parent.horizontalCenter
            active: Settings.values.launcher
            visible: active
            sourceComponent: Component {
                LeftSidebarButton {}
            }
        }
        BarPanel {
            padding: 0
            BarSpaces {
                width: parent.width
            }
        }
        BarPanel {
            BarMusic {
                width: parent.width
            }
        }
    }

    Column {
        id: middle
        readonly property real ceiling: top.y + top.height + root.breath
        readonly property real floor: bottom.y - root.breath - height
        y: Math.round(Math.max(ceiling, Math.min((root.height - height) / 2, floor)))
        width: parent.width
        spacing: root.breath

        BarPanel {
            padding: 10
            BarClock {
                width: parent.width
            }
        }
        BarModules {
            width: parent.width
            visible: implicitHeight > 0
        }
    }

    Column {
        id: bottom
        y: parent.height - height - root.margin
        width: parent.width
        spacing: root.breath

        BarPanel {
            padding: 9
            BarResources {
                width: parent.width
            }
        }
        Loader {
            width: parent.width
            active: Battery.available
            visible: active
            sourceComponent: Component {
                BatteryIndicator {}
            }
        }
        BarPanel {
            BarTray {
                width: parent.width
            }
        }
        BarPanel {
            padding: 2
            BarStatus {
                width: parent.width
            }
        }
    }
}
