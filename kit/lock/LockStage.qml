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

    LockClock {
        id: clock
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round(root.height * 0.1)
        grain: Math.max(6, Math.round(root.height / 62))
    }

    Outlet {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: clock.bottom
        anchors.topMargin: clock.grain
        width: Math.min(parent.width * 0.6, 720)
        spacing: clock.grain
        enabled: false
        name: "lock"
    }

    LockDesk {
        id: desk
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.round(root.height * 0.05)
        context: root.context
        controlled: root.controlled
        refused: root.refused
        checking: root.checking
    }
}
