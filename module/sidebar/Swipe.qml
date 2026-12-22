import QtQuick

DragHandler {
    id: root
    property real shift: 0
    property bool leaving: false
    property int threshold: 70
    signal dismissed()

    target: null
    xAxis.enabled: true
    yAxis.enabled: false
    onActiveTranslationChanged: {
        if (active)
            shift = activeTranslation.x;
    }
    onActiveChanged: {
        if (active || leaving)
            return;
        if (Math.abs(shift) > threshold)
            leave(shift < 0 ? -1 : 1);
        else
            shift = 0;
    }

    function leave(side) {
        if (leaving)
            return;
        leaving = true;
        shift = side * ((parent?.width ?? 400) + 30);
        farewell.start();
    }

    property NumberAnimation glide: NumberAnimation {
        duration: 180
        easing.type: Easing.OutCubic
    }

    Behavior on shift {
        enabled: !root.active
        animation: root.glide
    }

    property Timer farewell: Timer {
        interval: 190
        onTriggered: root.dismissed()
    }
}
