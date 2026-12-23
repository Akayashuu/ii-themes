import QtQuick
import qs
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.bar
import qs.modules.ii.verticalBar as Tall
import qs.modules.kit.core
import qs.services

Item {
    id: root
    readonly property bool vertical: Style.vertical
    readonly property string form: Style.barForm
    readonly property bool cramped: !vertical && width < Appearance.sizes.barShortenScreenWidthThreshold
    readonly property bool detached: form === "islands" || form === "capsule"
    readonly property real edge: vertical ? height : width
    readonly property int breath: vertical ? 4 : 12
    readonly property int aisle: vertical ? 6 : 12
    readonly property int rim: detached ? vertical ? 8 : 16 : vertical ? 6 : Math.max(10, Appearance.rounding.screenRounding / 2)
    readonly property int hull: start.span + heart.span + end.span + aisle * 4
    readonly property real origin: form === "capsule" ? Math.max(rim, Math.round((edge - hull) / 2) + aisle) : rim
    readonly property list<var> clusters: [start, heart, end].map(({ from, to }) => ({ from, to }))

    Loader {
        anchors.fill: parent
        active: Config.options.bar.showBackground
        sourceComponent: ({ islands, horizon, capsule })[root.form] ?? strip
    }
    Component {
        id: strip
        StripGround {
            clusters: root.clusters
            aisle: root.aisle
        }
    }
    Component {
        id: islands
        IslandsGround {
            clusters: root.clusters
        }
    }
    Component {
        id: horizon
        HorizonGround {
            clusters: root.clusters
            aisle: root.aisle
        }
    }
    Component {
        id: capsule
        CapsuleGround {
            from: start.from - root.aisle
            to: end.to + root.aisle
        }
    }

    FocusedScrollMouseArea {
        width: root.vertical ? parent.width : heart.from
        height: root.vertical ? heart.from : parent.height
        acceptedButtons: Qt.NoButton
        onScrollDown: Brightness.decreaseBrightness()
        onScrollUp: Brightness.increaseBrightness()
        onMovedAway: GlobalStates.osdBrightnessOpen = false
    }
    FocusedScrollMouseArea {
        x: root.vertical ? 0 : heart.to
        y: root.vertical ? heart.to : 0
        width: parent.width - x
        height: parent.height - y
        onScrollDown: Audio.decrementVolume()
        onScrollUp: Audio.incrementVolume()
        onMovedAway: GlobalStates.osdVolumeOpen = false
        onPressed: GlobalStates.sidebarRightOpen = !GlobalStates.sidebarRightOpen
    }

    BarCluster {
        id: start
        from: root.origin
        spacing: root.breath

        BarPanel {
            padding: 0
            wanted: Settings.values.launcher

            Loader {
                active: Settings.values.launcher
                sourceComponent: Component {
                    LeftSidebarButton {}
                }
            }
        }
        BarPanel {
            padding: 0
            BarSpaces {}
        }
        BarPanel {
            wanted: !root.cramped
            BarMusic {}
        }
    }

    BarCluster {
        id: heart
        readonly property real ceiling: start.to + root.breath + root.aisle
        readonly property real floor: end.from - root.breath - root.aisle - span
        from: root.form === "capsule" ? start.to + root.aisle : Math.round(Math.max(ceiling, Math.min((root.edge - span) / 2, floor)))
        spacing: root.breath

        BarPanel {
            padding: 10
            BarClock {}
        }
        Loader {
            width: parent.width
            active: root.vertical
            visible: active && item?.implicitHeight > 0
            sourceComponent: Component {
                BarModules {}
            }
        }
    }

    BarCluster {
        id: end
        from: root.form === "capsule" ? start.to + heart.span + root.aisle * 2 : root.edge - span - root.rim
        spacing: root.breath

        BarPanel {
            wanted: !root.vertical
            Loader {
                active: !root.vertical
                sourceComponent: Component {
                    BarModules {}
                }
            }
        }
        BarPanel {
            padding: 9
            wanted: !root.cramped
            BarResources {}
        }
        BarPanel {
            padding: 0
            wanted: Battery.available
            Loader {
                active: Battery.available
                sourceComponent: root.vertical ? tallBattery : longBattery

                Component {
                    id: tallBattery
                    Tall.BatteryIndicator {}
                }
                Component {
                    id: longBattery
                    BatteryIndicator {}
                }
            }
        }
        BarPanel {
            BarTray {}
        }
        BarPanel {
            padding: 2
            BarStatus {}
        }
    }
}
