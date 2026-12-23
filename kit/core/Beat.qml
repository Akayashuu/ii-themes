import QtQuick

QtObject {
    id: root
    property bool running: true
    property int interval: 90
    readonly property bool listening: running && Style.animated === true
    readonly property int stride: Pulse.strideOf(interval)
    property bool enrolled: false

    signal triggered()

    function enrol(wished) {
        if (enrolled === wished)
            return;
        enrolled = wished;
        Pulse.listeners += wished ? 1 : -1;
    }

    onListeningChanged: enrol(listening)
    Component.onCompleted: enrol(listening)
    Component.onDestruction: {
        if (enrolled)
            Pulse.listeners--;
    }

    readonly property Connections metronome: Connections {
        target: Pulse
        enabled: root.enrolled

        function onStruck() {
            if (Pulse.count % root.stride === 0)
                root.triggered();
        }
    }
}
