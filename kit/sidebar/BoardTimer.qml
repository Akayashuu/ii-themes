import QtQuick
import qs.services
import qs.modules.common.widgets
import qs.modules.kit.controls
import qs.modules.kit.core

Item {
    id: root
    property bool racing: TimerService.stopwatchRunning
    readonly property var skin: Style.skin
    readonly property bool running: racing ? TimerService.stopwatchRunning : TimerService.pomodoroRunning
    readonly property var laps: TimerService.stopwatchLaps
    readonly property bool pristine: racing ? TimerService.stopwatchTime === 0 : TimerService.pomodoroSecondsLeft >= TimerService.pomodoroLapDuration && TimerService.pomodoroCycle === 0 && !TimerService.pomodoroBreak
    readonly property string stage: TimerService.pomodoroLongBreak ? Lang.tr("Long break") : TimerService.pomodoroBreak ? Lang.tr("Break") : Lang.tr("Focus")

    function clockOf(seconds) {
        return `${Math.floor(seconds / 60).toString().padStart(2, "0")}:${Math.floor(seconds % 60).toString().padStart(2, "0")}`;
    }

    function hundredths(time) {
        return Math.floor(time % 100).toString().padStart(2, "0");
    }

    function toggle() {
        if (racing)
            TimerService.toggleStopwatch();
        else
            TimerService.togglePomodoro();
    }

    function reset() {
        if (racing)
            TimerService.stopwatchReset();
        else
            TimerService.resetPomodoro();
    }

    function handle(event) {
        const keys = {
            [Qt.Key_PageDown]: () => root.racing = true,
            [Qt.Key_PageUp]: () => root.racing = false,
            [Qt.Key_Space]: toggle,
            [Qt.Key_S]: toggle,
            [Qt.Key_R]: reset,
            [Qt.Key_L]: () => TimerService.stopwatchRecordLap()
        };
        if (!keys[event.key])
            return false;
        keys[event.key]();
        return true;
    }

    Row {
        id: modes
        spacing: 6

        KitButton {
            implicitHeight: 24
            text: "Pomodoro"
            lit: !root.racing
            onClicked: root.racing = false
        }
        KitButton {
            implicitHeight: 24
            text: Lang.tr("Stopwatch")
            lit: root.racing
            onClicked: root.racing = true
        }
    }

    PixelText {
        id: digits
        x: 2
        y: 42
        pixelSize: 6
        text: root.clockOf(root.racing ? TimerService.stopwatchTime / 100 : TimerService.pomodoroSecondsLeft)
        color: root.running ? root.skin.glow : root.skin.ink
    }
    PixelText {
        visible: root.racing
        x: digits.x + digits.width + 9
        y: 66
        pixelSize: 3
        text: root.hundredths(TimerService.stopwatchTime)
        color: root.skin.dim
    }

    Column {
        visible: !root.racing
        anchors.right: parent.right
        y: 46
        spacing: 8

        KitLabel {
            anchors.right: parent.right
            font.weight: Font.Bold
            color: root.skin.ink
            text: root.stage
        }
        Row {
            anchors.right: parent.right
            spacing: 4

            Repeater {
                model: TimerService.cyclesBeforeLongBreak
                delegate: Rectangle {
                    required property int index
                    width: 9
                    height: 9
                    color: index <= TimerService.pomodoroCycle ? root.skin.glow : Qt.alpha(root.skin.ink, 0.2)
                }
            }
        }
    }

    StyledListView {
        visible: root.racing
        anchors.right: parent.right
        y: 36
        width: 118
        height: 100
        clip: true
        spacing: 2
        popin: false
        animateAppearance: false
        model: root.laps.length
        delegate: Item {
            required property int index
            readonly property int number: root.laps.length - index
            width: ListView.view?.width ?? 0
            height: 17

            KitLabel {
                font.pixelSize: 12
                color: root.skin.dim
                text: Lang.tr("Lap %1", parent.number)
            }
            KitLabel {
                anchors.right: parent.right
                font.pixelSize: 12
                color: root.skin.ink
                text: `${root.clockOf((root.laps[parent.number - 1] ?? 0) / 100)}.${root.hundredths(root.laps[parent.number - 1] ?? 0)}`
            }
        }
    }

    Meter {
        visible: !root.racing
        y: 112
        width: parent.width
        ratio: TimerService.pomodoroSecondsLeft / Math.max(1, TimerService.pomodoroLapDuration)
    }

    Row {
        anchors.bottom: parent.bottom
        spacing: 6

        KitButton {
            lit: !root.running
            icon: root.running ? "pause" : "play_arrow"
            text: root.running ? Lang.tr("Pause") : root.pristine ? Lang.tr("Start") : Lang.tr("Resume")
            onClicked: root.toggle()
        }
        KitButton {
            visible: root.racing
            enabled: root.running
            icon: "flag"
            text: Lang.tr("Lap")
            onClicked: TimerService.stopwatchRecordLap()
        }
        KitButton {
            enabled: !root.pristine
            icon: "restart_alt"
            text: Lang.tr("Reset")
            onClicked: root.reset()
        }
    }
}
