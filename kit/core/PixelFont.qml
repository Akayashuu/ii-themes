pragma Singleton

import QtQuick
import Quickshell

Singleton {
    readonly property string sheet: "0000000000" + "00005F0000" + "0007000700" + "147F147F14" + "242A7F2A12" + "2313086462" + "3649562050" + "0008070300" + "001C224100" + "0041221C00" + "2A1C7F1C2A" + "08083E0808" + "0080703000" + "0808080808" + "0000606000" + "2010080402"
        + "3E5149453E" + "00427F4000" + "7249494946" + "2141494D33" + "1814127F10" + "2745454539" + "3C4A494931" + "4121110907" + "3649494936" + "464949291E" + "0000140000" + "0040340000" + "0008142241" + "1414141414" + "0041221408" + "0201590906"
        + "3E415D594E" + "7C1211127C" + "7F49494936" + "3E41414122" + "7F4141413E" + "7F49494941" + "7F09090901" + "3E41415173" + "7F0808087F" + "00417F4100" + "2040413F01" + "7F08142241" + "7F40404040" + "7F021C027F" + "7F0408107F" + "3E4141413E"
        + "7F09090906" + "3E4151215E" + "7F09192946" + "2649494932" + "03017F0103" + "3F4040403F" + "1F2040201F" + "3F4038403F" + "6314081463" + "0304780403" + "6159494D43" + "007F414141" + "0204081020" + "004141417F" + "0402010204" + "4040404040"
        + "0003070800" + "2054547840" + "7F28444438" + "3844444428" + "384444287F" + "3854545418" + "00087E0902" + "18A4A49C78" + "7F08040478" + "00447D4000" + "2040403D00" + "7F10284400" + "00417F4000" + "7C04780478" + "7C08040478" + "3844444438"
        + "FC18242418" + "18242418FC" + "7C08040408" + "4854545424" + "04043F4424" + "3C4040207C" + "1C2040201C" + "3C4030403C" + "4428102844" + "4C9090907C" + "4464544C44"
    readonly property var extras: ({
        "€": [20, 62, 85, 85, 65],
        "♥": [14, 31, 62, 31, 14],
        "▶": [127, 62, 28, 8, 0],
        "★": [36, 60, 31, 60, 36],
        "■": [62, 62, 62, 62, 62],
        "°": [2, 5, 2],
        "·": [8],
        "•": [28, 28, 28],
        "×": [20, 8, 20]
    })
    readonly property var marks: ({
        "\u0300": [0, 1, 2, 0, 0],
        "\u0301": [0, 0, 2, 1, 0],
        "\u0302": [0, 2, 1, 2, 0],
        "\u0303": [0, 2, 1, 2, 1],
        "\u0308": [0, 1, 0, 1, 0],
        "\u0327": [0, 0, 128, 64, 0]
    })
    readonly property var cache: ({})

    function columnsOf(cluster) {
        if (cache[cluster])
            return cache[cluster];
        const character = cluster[0];
        const slot = character.charCodeAt(0) - 32;
        let columns = extras[character];
        if (!columns && slot >= 0 && slot * 10 < sheet.length)
            columns = [0, 1, 2, 3, 4].map(index => parseInt(sheet.slice(slot * 10 + index * 2, slot * 10 + index * 2 + 2), 16));
        columns = columns ?? [0, 0, 0, 0, 0];
        if (cluster.length > 1 && /[a-zC]/.test(character)) {
            const crown = [...cluster.slice(1)].map(mark => marks[mark] ?? [0, 0, 0, 0, 0]);
            columns = columns.map((bits, index) => crown.reduce((sum, mark) => sum | mark[index], character === "i" ? bits & 126 : bits));
        }
        if (character === " ")
            columns = [0, 0, 0];
        else if (!/\d/.test(character))
            columns = trim(columns);
        cache[cluster] = columns;
        return columns;
    }

    function trim(columns) {
        const inked = columns.map((bits, index) => bits ? index : -1).filter(index => index >= 0);
        return inked.length ? columns.slice(inked[0], inked[inked.length - 1] + 1) : columns;
    }

    function plain(text) {
        return text.normalize("NFD").replace(/…/g, "...").replace(/[\u2010-\u2015\u2212]/g, "-").replace(/[\u2018\u2019]/g, "'").replace(/[\u201c\u201d]/g, "\"")
            .replace(/œ/g, "oe").replace(/[\u200b-\u200d\ufe0f]/g, "").replace(/\s+/g, " ");
    }

    function covers(text) {
        return Array.from(plain(text)).every(character => character >= " " && character <= "z" || extras[character] || character >= "\u0300" && character <= "\u036f");
    }

    function layout(text) {
        const columns = [];
        for (const cluster of plain(text).match(/.[\u0300-\u036f]*/gu) ?? [])
            columns.push(...columnsOf(cluster), 0);
        columns.pop();
        return columns;
    }
}
