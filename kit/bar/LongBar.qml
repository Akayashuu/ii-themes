import QtQuick
import Quickshell
import Quickshell.Widgets
import qs
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.bar
import qs.modules.kit.core
import qs.modules.kit.wallpaper
import qs.services

ClippingRectangle {
    id: root
    readonly property bool floating: Config.options.bar.cornerStyle === 1
    readonly property int margin: floating ? 10 : Math.max(10, Appearance.rounding.screenRounding / 2)
    readonly property int breath: 12
    readonly property bool cramped: width < Appearance.sizes.barShortenScreenWidthThreshold

    anchors.fill: parent
    anchors.margins: floating ? Appearance.sizes.hyprlandGapsOut : 0
    radius: floating ? Appearance.rounding.windowRounding : 0
    color: Config.options.bar.showBackground ? Style.barGround : "transparent"

    Strand {
        anchors.fill: parent
        visible: Config.options.bar.showBackground
        vitals: Climate.vitals
    }
    BarVeil {
        width: left.x + left.width + root.breath
        height: parent.height
        across: true
        above: false
    }
    BarVeil {
        x: middle.x - root.breath
        width: middle.width + root.breath * 2
        height: parent.height
        across: true
    }
    BarVeil {
        x: right.x - root.breath
        width: parent.width - x
        height: parent.height
        across: true
        below: false
    }

    Rectangle {
        y: Config.options.bar.bottom ? 0 : parent.height - 1
        visible: !root.floating && Config.options.bar.showBackground
        width: parent.width
        height: 1
        color: Qt.alpha(Style.skin.ink, 0.12)
    }

    FocusedScrollMouseArea {
        width: middle.x
        height: parent.height
        acceptedButtons: Qt.NoButton
        onScrollDown: Brightness.decreaseBrightness()
        onScrollUp: Brightness.increaseBrightness()
        onMovedAway: GlobalStates.osdBrightnessOpen = false
    }
    FocusedScrollMouseArea {
        x: middle.x + middle.width
        width: parent.width - x
        height: parent.height
        onScrollDown: Audio.decrementVolume()
        onScrollUp: Audio.incrementVolume()
        onMovedAway: GlobalStates.osdVolumeOpen = false
        onPressed: GlobalStates.sidebarRightOpen = !GlobalStates.sidebarRightOpen
    }

    Row {
        id: left
        x: root.margin
        height: parent.height
        spacing: root.breath

        Loader {
            anchors.verticalCenter: parent.verticalCenter
            active: Settings.values.launcher
            visible: active
            sourceComponent: Component {
                LeftSidebarButton {}
            }
        }
        BarSpaces {
            anchors.verticalCenter: parent.verticalCenter
        }
        BarMusic {
            anchors.verticalCenter: parent.verticalCenter
            visible: !root.cramped
        }
    }

    BarClock {
        id: middle
        x: Math.round(Math.max(left.x + left.width + root.breath * 2, Math.min((parent.width - width) / 2, right.x - width - root.breath * 2)))
        anchors.verticalCenter: parent.verticalCenter
    }

    Row {
        id: right
        x: parent.width - width - root.margin
        height: parent.height
        spacing: root.breath

        BarModules {
            anchors.verticalCenter: parent.verticalCenter
            visible: implicitWidth > 0
        }
        BarResources {
            anchors.verticalCenter: parent.verticalCenter
            visible: !root.cramped
        }
        Loader {
            anchors.verticalCenter: parent.verticalCenter
            active: Battery.available
            visible: active
            sourceComponent: Component {
                BatteryIndicator {}
            }
        }
        BarTray {
            anchors.verticalCenter: parent.verticalCenter
        }
        BarStatus {
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}
