import QtQuick
import Quickshell
import qs.modules.kit.core

Scope {
    Feed {
        command: ["bash", "-c", "echo oops; echo '{\"beat\": 1}'"]
        pause: 200
        onReceived: message => Probe.beats += message.beat
        onGarbled: Probe.garbled++
    }
}
