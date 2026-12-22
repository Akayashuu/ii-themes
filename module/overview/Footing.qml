pragma Singleton

import QtQuick
import Quickshell

Singleton {
    property var steps: ({})

    function lastOn(name, fallback) {
        return steps[name] ?? fallback;
    }

    function tread(name, place) {
        steps[name] = place;
    }
}
