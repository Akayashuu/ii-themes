import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.kit.core
import qs.services

PanelWindow {
    id: root
    readonly property var options: Config.options.bar
    readonly property bool vertical: Style.vertical
    readonly property bool opposite: options.bottom
    readonly property bool floating: options.cornerStyle === 1
    readonly property bool hugging: options.cornerStyle === 0 && options.showBackground && Style.barForm === "strip"
    readonly property real breadth: vertical ? Appearance.sizes.verticalBarWidth : Appearance.sizes.barHeight
    readonly property real seat: vertical ? Appearance.sizes.baseVerticalBarWidth : Appearance.sizes.baseBarHeight
    readonly property real curve: Appearance.rounding.screenRounding
    readonly property bool shown: !options.autoHide.enable || hover.containsMouse || summoned
    readonly property int overflow: Config.options.interactions.deadPixelWorkaround.enable ? -1 : 0
    property bool summoned: false
    property real withdrawn: shown ? 0 : breadth

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    exclusiveZone: options.autoHide.enable && !(shown && options.autoHide.pushWindows) ? 0 : seat + (floating ? Appearance.sizes.hyprlandGapsOut : 0)
    implicitWidth: breadth + curve
    implicitHeight: breadth + curve
    WlrLayershell.namespace: vertical ? "quickshell:verticalBar" : "quickshell:bar"

    anchors {
        left: !vertical || !opposite
        right: !vertical || opposite
        top: vertical || !opposite
        bottom: vertical || opposite
    }
    margins {
        right: anchors.right ? overflow : 0
        bottom: anchors.bottom ? overflow : 0
    }
    mask: Region {
        item: reach
    }

    Component.onCompleted: GlobalFocusGrab.addPersistent(root)
    Component.onDestruction: GlobalFocusGrab.removePersistent(root)

    Behavior on withdrawn {
        animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
    }

    Timer {
        id: patience
        interval: root.options.autoHide.showWhenPressingSuper.delay
        onTriggered: root.summoned = true
    }
    Connections {
        target: GlobalStates

        function onSuperDownChanged() {
            if (!root.options.autoHide.showWhenPressingSuper.enable)
                return;
            if (GlobalStates.superDown)
                return patience.restart();
            patience.stop();
            root.summoned = false;
        }
    }

    MouseArea {
        id: hover
        anchors.fill: parent
        hoverEnabled: true

        Item {
            id: reach
            readonly property real margin: root.options.autoHide.hoverRegionWidth
            x: stage.x - (root.vertical ? margin : 0)
            y: stage.y - (root.vertical ? 0 : margin)
            width: stage.width + (root.vertical ? margin * 2 : 0)
            height: stage.height + (root.vertical ? 0 : margin * 2)
        }

        BarStage {
            id: stage
            readonly property real place: root.opposite ? root.curve + root.withdrawn : -root.withdrawn
            x: root.vertical ? place : 0
            y: root.vertical ? 0 : place
            width: root.vertical ? root.breadth : parent.width
            height: root.vertical ? parent.height : root.breadth
        }

        Repeater {
            model: root.hugging ? 2 : 0
            delegate: RoundCorner {
                required property int index
                readonly property bool last: index === 1
                readonly property real beside: root.opposite ? stage.place - root.curve : stage.place + root.breadth
                readonly property real end: last ? (root.vertical ? parent.height : parent.width) - implicitSize : 0
                x: root.vertical ? beside : end
                y: root.vertical ? end : beside
                implicitSize: root.curve
                color: Style.barGround
                corner: {
                    const right = root.vertical ? root.opposite : last;
                    const bottom = root.vertical ? last : root.opposite;
                    if (bottom)
                        return right ? RoundCorner.CornerEnum.BottomRight : RoundCorner.CornerEnum.BottomLeft;
                    return right ? RoundCorner.CornerEnum.TopRight : RoundCorner.CornerEnum.TopLeft;
                }
            }
        }
    }
}
