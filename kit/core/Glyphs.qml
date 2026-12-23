import QtQuick

Item {
    id: root
    required property string alphabet
    property real time: 0
    property int cellWidth: 9
    property int cellHeight: 11
    default property alias cells: sheet.data

    Item {
        id: sheet
        readonly property real concealed: ((root.parent?.concealed ?? 0) - root.y) / root.cellHeight
        width: Math.ceil(root.width / root.cellWidth)
        height: Math.ceil(root.height / root.cellHeight)
    }

    Canvas {
        id: typeface
        readonly property var look: [root.alphabet, Style.family, width, height]
        antialiasing: false
        width: root.alphabet.length * root.cellWidth
        height: root.cellHeight
        onLookChanged: requestPaint()
        onPaint: {
            const context = getContext("2d");
            context.reset();
            context.font = `${root.cellHeight}px "${Style.family}"`;
            context.fillStyle = "#ffffff";
            [...root.alphabet].forEach((letter, place) => context.fillText(letter, place * root.cellWidth, root.cellHeight - 1));
        }
    }

    ShaderEffectSource {
        id: inks
        visible: false
        smooth: false
        hideSource: true
        sourceItem: sheet
        textureSize: Qt.size(sheet.width, sheet.height)
    }

    ShaderEffectSource {
        id: stamps
        visible: false
        smooth: false
        hideSource: true
        sourceItem: typeface
        textureSize: Qt.size(typeface.width, typeface.height)
    }

    ShaderEffect {
        readonly property var cells: inks
        readonly property var letters: stamps
        readonly property vector2d grid: Qt.vector2d(sheet.width, sheet.height)
        readonly property vector2d cell: Qt.vector2d(root.cellWidth, root.cellHeight)
        readonly property real count: root.alphabet.length
        readonly property real time: root.time
        width: sheet.width * root.cellWidth
        height: sheet.height * root.cellHeight
        fragmentShader: Qt.resolvedUrl("../shaders/glyphs.frag.qsb")
    }
}
