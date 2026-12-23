import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.kit.controls
import qs.modules.kit.core

Item {
    id: root
    required property var toplevel
    required property var facts
    required property var realm
    readonly property var atlas: realm.atlas
    readonly property var chart: HyprlandData.monitors.find(monitor => monitor.id === root.facts?.monitor) ?? atlas.chart
    readonly property int place: facts?.workspace?.id ?? 1
    readonly property size span: atlas.measure(chart)
    readonly property var berth: realm.spot(place)
    readonly property real stretchX: atlas.options.scale * berth.width / span.width
    readonly property real stretchY: atlas.options.scale * berth.height / span.height
    readonly property real homeX: berth.x + Math.max(0, ((facts?.at[0] ?? 0) - (chart?.x ?? 0) - (chart?.reserved[0] ?? 0)) * stretchX)
    readonly property real homeY: berth.y + Math.max(0, ((facts?.at[1] ?? 0) - (chart?.y ?? 0) - (chart?.reserved[1] ?? 0)) * stretchY)
    readonly property bool away: facts?.monitor !== atlas.chart?.id
    readonly property bool held: touch.pressed
    readonly property int shortest: Math.min(width, height)
    property bool gliding: false
    property bool landed: false

    x: homeX
    y: homeY
    z: Drag.active ? 100000 : berth.depth * 100 + 1 + (facts?.floating ? 1 : 0) + (facts?.fullscreen ? 2 : 0)
    width: Math.max(12, (facts?.size[0] ?? 0) * stretchX)
    height: Math.max(12, (facts?.size[1] ?? 0) * stretchY)
    opacity: Drag.active ? 0.85 : 1

    Drag.source: root
    Drag.hotSpot.x: width / 2
    Drag.hotSpot.y: height / 2

    Behavior on x {
        enabled: root.gliding && !touch.drag.active
        NumberAnimation {
            duration: 200
            easing.type: Easing.OutCubic
        }
    }
    Behavior on y {
        enabled: root.gliding && !touch.drag.active
        NumberAnimation {
            duration: 200
            easing.type: Easing.OutCubic
        }
    }

    onPlaceChanged: {
        if (landed)
            glide();
    }

    function glide() {
        gliding = true;
        arrival.restart();
    }

    function settle() {
        glide();
        x = Qt.binding(() => homeX);
        y = Qt.binding(() => homeY);
    }

    function release() {
        const wished = atlas.target;
        Drag.active = false;
        atlas.source = -1;
        if (wished !== -1 && wished !== place) {
            Hyprland.dispatch(`hl.dsp.window.move({ workspace = ${wished}, follow = false, window = "address:${facts?.address}" })`);
            homecoming.restart();
        } else if (!facts?.floating) {
            homecoming.restart();
        } else if (touch.moved) {
            const across = Math.round((chart?.x ?? 0) + (chart?.reserved[0] ?? 0) + (x - berth.x) / stretchX);
            const down = Math.round((chart?.y ?? 0) + (chart?.reserved[1] ?? 0) + (y - berth.y) / stretchY);
            Hyprland.dispatch(`hl.dsp.window.move({ x = ${across}, y = ${down}, window = "address:${facts?.address}" })`);
        }
    }

    Timer {
        interval: 100
        running: Boolean(root.facts) && root.realm.height > 0
        onTriggered: root.landed = true
    }

    Timer {
        id: homecoming
        interval: Config.options.hacks.arbitraryRaceConditionDelay
        onTriggered: root.settle()
    }

    Timer {
        id: arrival
        interval: 260
        onTriggered: root.gliding = false
    }

    ClippingRectangle {
        anchors.fill: parent
        radius: Style.pixelated ? 0 : 8
        color: Style.barGround
        opacity: root.away && !touch.containsMouse ? 0.5 : 1

        ScreencopyView {
            anchors.fill: parent
            captureSource: GlobalStates.overviewOpen ? root.toplevel : null
            live: true
        }
        Rectangle {
            anchors.fill: parent
            color: root.held ? Style.skin.glow : Style.barGround
            opacity: root.held ? 0.22 : touch.containsMouse ? 0 : 0.18
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: Style.pixelated ? 0 : 8
        color: "transparent"
        border.width: touch.containsMouse || root.held ? 3 : 2
        border.color: touch.containsMouse || root.held ? Style.skin.glow : Qt.tint(Style.barGround, Style.skin.edge)
    }

    Slab {
        id: badge
        readonly property bool centered: root.atlas.options.centerIcons
        readonly property int side: Math.max(12, Math.min(52, Math.round(root.shortest * 0.42)))
        x: centered ? (root.width - width) / 2 : 6
        y: centered ? (root.height - height) / 2 : root.height - height - 6
        width: side
        height: side
        color: Qt.alpha(Style.barGround, 1)

        IconImage {
            anchors.centerIn: parent
            implicitSize: Math.round(badge.side * 0.68)
            mipmap: true
            source: Quickshell.iconPath(AppSearch.guessIcon(root.facts?.class), "image-missing")
        }
    }

    MouseArea {
        id: touch
        property bool moved: false
        anchors.fill: parent
        hoverEnabled: true
        onContainsMouseChanged: root.realm.hover(root.place, containsMouse)
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        drag.target: root
        drag.smoothed: false
        onPressed: mouse => {
            moved = false;
            root.atlas.source = root.place;
            root.Drag.hotSpot.x = mouse.x;
            root.Drag.hotSpot.y = mouse.y;
            root.Drag.active = true;
        }
        onPositionChanged: moved = moved || drag.active
        onReleased: root.release()
        onCanceled: {
            root.Drag.active = false;
            root.atlas.source = -1;
            root.settle();
        }
        onClicked: mouse => {
            if (!root.facts || moved)
                return;
            if (mouse.button === Qt.MiddleButton) {
                Hyprland.dispatch(`hl.dsp.window.close({window = "address:${root.facts.address}"})`);
                return;
            }
            GlobalStates.overviewOpen = false;
            Hyprland.dispatch(`hl.dsp.focus({window = "address:${root.facts.address}"})`);
        }

        StyledToolTip {
            extraVisibleCondition: false
            alternativeVisibleCondition: touch.containsMouse && !root.Drag.active
            text: `${root.facts?.title}\n[${root.facts?.class}] ${root.facts?.xwayland ? "[XWayland] " : ""}`
        }
    }
}
