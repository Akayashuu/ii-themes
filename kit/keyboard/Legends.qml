pragma Singleton

import QtQuick
import Quickshell
import qs.services

Singleton {
    id: root
    readonly property var printed: ({
        fr: [
            [41, "²", "²"],
            [2, "&é\"'(-è_çà)=", "1234567890°+"],
            [16, "azertyuiop^$", "AZERTYUIOP¨£"],
            [30, "qsdfghjklmù", "QSDFGHJKLM%"],
            [43, "*", "µ"],
            [44, "wxcvbn,;:!", "WXCVBN?./§"]
        ]
    })
    readonly property var legends: (printed[HyprlandXkb.currentLayoutCode.slice(0, 2)] ?? []).reduce(spread, {})

    function spread(known, [first, plain, shifted]) {
        [...plain].forEach((letter, rank) => known[first + rank] = { label: letter, labelShift: shifted[rank] });
        return known;
    }

    function labelled(key) {
        return Object.assign({}, key, legends[key.keycode]);
    }
}
