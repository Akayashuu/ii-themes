import QtQuick

QtObject {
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
    property real border: 1
    property real radius: 0
    property real gap: 8
    property real padding: 10
    property real clearing: 214
    property var words: ({})

    function word(key, usual) {
        return words[key] ?? usual;
    }
}
