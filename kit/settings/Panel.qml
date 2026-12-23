import QtQuick
import qs.modules.kit.core
import qs.modules.kit.outfit

Rectangle {
    id: root
    default property alias content: body.data
    property string title: ""
    property string note: ""
    property bool hot: false

    width: parent?.width ?? 0
    implicitHeight: stack.implicitHeight + 40
    color: Style.footing
    radius: Style.pixelated ? 0 : 14
    border.width: hot ? 2 : 1
    border.color: hot ? Style.skin.alarm : Outfit.shade(0.17)

    Column {
        id: stack
        x: 24
        y: 20
        width: root.width - 48
        spacing: 18

        Column {
            visible: root.title !== ""
            width: parent.width
            spacing: 3

            KitLabel {
                width: parent.width
                elide: Text.ElideRight
                font.pixelSize: 20
                font.weight: Font.Bold
                color: root.hot ? Style.skin.alarm : Style.skin.ink
                text: root.title
            }
            KitLabel {
                visible: root.note !== ""
                width: parent.width
                wrapMode: Text.Wrap
                font.pixelSize: Style.noteSize
                color: Style.noteInk
                text: root.note
            }
        }

        Column {
            id: body
            width: parent.width
            spacing: 14
        }
    }
}
