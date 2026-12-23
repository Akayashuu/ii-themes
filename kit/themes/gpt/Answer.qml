import QtQuick

Item {
    default property alias content: sentences.data
    property alias turn: portrait.turn
    property alias idle: portrait.idle
    width: parent.width
    height: Math.max(portrait.height, sentences.implicitHeight)
    Avatar {
        id: portrait
    }
    Column {
        id: sentences
        x: 36
        width: parent.width - 36
        spacing: 8
    }
}
