pragma Singleton

import QtQuick
import Quickshell
import qs.services

Singleton {
    id: root
    readonly property string country: HyprlandXkb.currentLayoutCode.slice(0, 2)
    readonly property var letters: ({
        fr: ["azertyuiop", "qsdfghjklm", "wxcvbn"],
        be: ["azertyuiop", "qsdfghjklm", "wxcvbn"],
        de: ["qwertzuiop", "asdfghjkl", "yxcvbnm"],
        at: ["qwertzuiop", "asdfghjkl", "yxcvbnm"],
        ch: ["qwertzuiop", "asdfghjkl", "yxcvbnm"]
    }[country] ?? ["qwertyuiop", "asdfghjkl", "zxcvbnm"])
    readonly property var punctuation: letters[1].endsWith("m") ? [
        [["comma"], ","],
        [["semicolon", "period"], ";"],
        [["colon", "slash"], ":"],
        [["exclam"], "!"]
    ] : [
        [["comma"], ","],
        [["period", "semicolon"], "."],
        [["slash", "colon"], "/"]
    ]
    readonly property var rows: [
        [[["escape"], "Esc", 1.5], ...Array.from({ length: 12 }, (_, rank) => [[`f${rank + 1}`], `F${rank + 1}`]), [["print"], "PrtSc", 1.25], [["delete"], "Del", 1.25]],
        [[["grave", "twosuperior"], "`"], ...[..."1234567890"].map((digit, rank) => [[digit, `code:${rank + 10}`], digit]), [["minus"], "-"], [["equal", "plus"], "="], [["backspace"], "Back", 3]],
        [[["tab"], "Tab", 1.5], ...caps(letters[0]), [["bracketleft"], "["], [["bracketright"], "]"], [["backslash", "hash"], "#", 2.5]],
        [[["caps"], "Caps", 1.75], ...caps(letters[1]), [["apostrophe"], "'"], [["return", "kp_enter"], "Enter", 13.25 - letters[1].length]],
        [[["shift"], "Shift", 2.25], ...caps(letters[2]), ...punctuation, [["shift"], "Shift", 13.75 - letters[2].length - punctuation.length]],
        [[["ctrl"], "Ctrl", 1.5], [["super"], "Super", 1.5], [["alt"], "Alt", 1.5], [["space"], "", 5.5], [["alt"], "Alt", 1.5], [["ctrl"], "Ctrl", 1.5], [["left"], "←"], [["up", "down", "page_up", "page_down"], "↕"], [["right"], "→"]]
    ]
    readonly property var pointer: [
        { names: ["mouse:272"], label: "L", x: 16.5, y: 1, breadth: 1 },
        { names: ["mouse_up", "mouse_down", "mouse:274"], label: "↕", x: 17.5, y: 1, breadth: 1 },
        { names: ["mouse:273"], label: "R", x: 18.5, y: 1, breadth: 1 },
        { names: ["mouse:275", "mouse:276"], label: "", x: 16.5, y: 2, breadth: 3 }
    ]
    readonly property var keys: [...rows.map(seat).reduce((all, row) => all.concat(row), []), ...pointer]
    readonly property size span: Qt.size(19.5, rows.length)

    function caps(line) {
        return [...line].map(letter => [[letter], letter.toUpperCase()]);
    }

    function seat(row, y) {
        let x = 0;
        return row.map(([names, label, breadth = 1]) => {
            const key = { names, label, x, y, breadth };
            x += breadth;
            return key;
        });
    }
}
