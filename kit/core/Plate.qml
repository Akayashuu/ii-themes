import QtQuick

Item {
    id: root
    default property alias content: body.data
    property string title: ""
    property string aside: ""
    property bool hot: false
    property int place: 0
    property bool bare: false
    readonly property var skin: Style.skin
    readonly property int margin: bare ? 0 : skin.padding

    implicitHeight: stack.implicitHeight + margin * 2

    Slot {
        anchors.fill: parent
        visible: !root.bare
        name: "kit.plate"
        given: ({ place: root.place, hot: root.hot, title: root.title })
        fallback: Component {
            Rectangle {
                required property int place
                required property bool hot
                required property string title
                color: Style.skin.plate
                radius: Style.skin.radius
                border.width: Style.skin.border
                border.color: hot ? Style.skin.alarm : Style.skin.edge
            }
        }
    }

    Column {
        id: stack
        x: root.margin
        y: root.margin
        width: root.width - root.margin * 2
        spacing: 7

        Item {
            visible: root.title !== ""
            width: parent.width
            height: heading.implicitHeight

            KitLabel {
                id: heading
                width: parent.width - note.implicitWidth - 8
                elide: Text.ElideRight
                font.pixelSize: 11
                font.weight: Font.Bold
                color: root.hot ? root.skin.alarm : root.skin.glow
                text: root.title
            }
            KitLabel {
                id: note
                anchors.right: parent.right
                font.pixelSize: 11
                color: root.skin.dim
                text: root.aside
            }
        }

        Column {
            id: body
            width: parent.width
            spacing: 6
        }
    }
}
