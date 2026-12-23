import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root
    property list<string> command
    property bool active: true
    property int pause: 5000
    property bool resting: false
    readonly property alias running: process.running

    signal received(var message)
    signal garbled(string line)

    function parse(line) {
        try {
            return JSON.parse(line);
        } catch (error) {
            return undefined;
        }
    }

    Process {
        id: process
        command: root.command
        running: root.active && !root.resting && root.command.length > 0
        onRunningChanged: {
            if (!running)
                root.resting = true;
        }
        stdout: SplitParser {
            onRead: line => {
                const message = root.parse(line);
                if (message === undefined)
                    root.garbled(line);
                else
                    root.received(message);
            }
        }
    }

    Timer {
        running: root.resting
        interval: root.pause
        onTriggered: root.resting = false
    }
}
