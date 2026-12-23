import QtQuick

NumberAnimation {
    id: root
    required property var timer
    property bool held: false
    property real ratio: 1

    target: root
    property: "ratio"
    from: 1
    to: 0
    onTimerChanged: rewind()
    onHeldChanged: rewind()

    function rewind() {
        stop();
        ratio = 1;
        if (!timer || held)
            return;
        duration = timer.interval;
        start();
    }
}
