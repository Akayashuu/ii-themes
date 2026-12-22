pragma Singleton

import QtQuick
import Quickshell

Singleton {
    function blend(base, tone, strength) {
        const from = Qt.color(base);
        const to = Qt.color(tone);
        return Qt.rgba(from.r + (to.r - from.r) * strength, from.g + (to.g - from.g) * strength, from.b + (to.b - from.b) * strength, 1);
    }
}
