import QtQuick

QtObject {
    id: root
    property color plate: Qt.alpha(Style.card, 0.8)
    property color edge: Qt.alpha(Style.accent, 0.4)
    property color ink: Style.text
    property color dim: Style.neutral
    property color glow: Style.accent
    property color alarm: Style.alert
    property color rise: Style.positive
    property color sky: Style.text
    property color skyDim: Style.neutral
    property color skyShade: Qt.alpha("#000000", 0.5)
    property color dusk: Qt.alpha(Style.card, 0.72)
    property var frame: [glow, Tones.blend(glow, Style.card, 0.6)]
    property real border: 1
    property real radius: 0
    property real gap: 8
    property real padding: 10
    property real clearing: 214
    property var words: ({})

    function brightness(tone) {
        return 0.3 * tone.r + 0.59 * tone.g + 0.11 * tone.b;
    }

    function facing(tone, ink = root.ink) {
        const distance = candidate => Math.abs(brightness(candidate) - brightness(tone));
        return [Style.card, plate, ink].map(candidate => Qt.alpha(candidate, 1)).reduce((best, candidate) => distance(candidate) > distance(best) ? candidate : best);
    }

    function word(key, usual) {
        return words[key] ?? usual;
    }
}
