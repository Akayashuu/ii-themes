pragma Singleton

import QtQuick
import Quickshell

Singleton {
    function blend(base, tone, strength) {
        const from = Qt.color(base);
        const to = Qt.color(tone);
        return Qt.rgba(from.r + (to.r - from.r) * strength, from.g + (to.g - from.g) * strength, from.b + (to.b - from.b) * strength, 1);
    }

    function ashen(ink) {
        const tone = Qt.color(ink);
        return blend(Style.card, Style.muted, 0.15 + tone.r * 0.3 + tone.g * 0.5 + tone.b * 0.15);
    }
}
