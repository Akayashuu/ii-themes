import QtQuick
import qs
import qs.modules.kit.core

MouseArea {
    id: root
    required property var context
    property bool controlled: false
    readonly property int typed: context.currentText.length
    readonly property bool checking: context.unlockInProgress
    readonly property bool refused: GlobalStates.screenUnlockFailed
    readonly property bool roused: typed > 0 || checking || refused
    readonly property var vitals: ({
        awake: roused,
        asleep: !roused,
        level: Math.min(1, typed / 12),
        agitation: checking ? 1 : Math.min(0.7, 0.15 + typed / 20),
        stormy: refused
    })

    hoverEnabled: true
    acceptedButtons: Qt.LeftButton
    onPressed: desk.take()
    onPositionChanged: desk.take()
    Component.onCompleted: desk.take()

    Keys.onPressed: event => {
        context.resetClearTimer();
        if (event.key === Qt.Key_Control)
            controlled = true;
        if (event.key === Qt.Key_Escape)
            context.currentText = "";
        desk.take();
    }
    Keys.onReleased: event => {
        if (event.key === Qt.Key_Control)
            controlled = false;
        desk.take();
    }

    Connections {
        target: root.context
        function onShouldReFocus() {
            desk.take();
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Style.card
    }

    LockScene {
        anchors.fill: parent
        vitals: root.vitals
    }

    LockGround {
        x: plan.sheet.x
        y: plan.sheet.y
        width: plan.sheet.width
        height: plan.sheet.height
        face: plan.face
        verdict: desk.verdict
        refused: root.refused
    }

    LockPlan {
        id: plan
        stage: root
        clock: clock
        outlet: outlet
        desk: desk
    }

    LockClock {
        id: clock
        x: plan.clockX
        y: plan.clockY
        grain: plan.grain
        leaning: plan.sided
        color: plan.framed ? Style.skin.ink : Style.skin.sky
        shade: plan.framed ? "transparent" : Style.skin.skyShade
    }

    Outlet {
        id: outlet
        x: plan.outletX
        y: plan.outletY
        width: plan.framed ? plan.breadth - plan.rim * 2 : Math.min(parent.width * 0.6, 720)
        spacing: clock.grain
        enabled: false
        name: "lock"
    }

    LockDesk {
        id: desk
        x: plan.deskX
        y: plan.deskY
        width: plan.deskWidth
        context: root.context
        controlled: root.controlled
        refused: root.refused
        checking: root.checking
    }
}
