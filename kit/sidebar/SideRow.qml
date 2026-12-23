import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.core

Item {
    id: root
    default property alias content: drawer.data
    property alias tail: tail.data
    property string icon: ""
    property string name: ""
    property string note: ""
    property bool lit: false
    property bool open: false
    property bool hollow: false
    property real unfolding: open ? 1 : 0
    readonly property var skin: Style.skin
    readonly property bool hovered: area.containsMouse
    readonly property color ground: Qt.tint(Style.footing, Qt.alpha(skin.ink, area.enabled && hovered ? 0.2 : 0.1))

    signal clicked()

    width: parent?.width ?? 0
    implicitHeight: area.height + unfolding * (drawer.height + 10)
    height: implicitHeight
    clip: true
    opacity: enabled ? 1 : 0.5

    Behavior on unfolding {
        enabled: Style.animated
        NumberAnimation {
            duration: 180
            easing.type: Easing.OutCubic
        }
    }

    Slab {
        anchors.fill: parent
        pressed: area.pressed
        raised: !root.hollow
        color: root.ground
    }

    MouseArea {
        id: area
        width: parent.width
        height: Style.roomy ? 62 : 46
        enabled: !root.hollow
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()

        Item {
            id: badge
            x: Style.roomy ? 12 : 6
            anchors.verticalCenter: parent.verticalCenter
            width: 34
            height: 34

            Slab {
                anchors.fill: parent
                raised: false
                color: root.lit ? root.skin.glow : Qt.tint(Style.barGround, Qt.alpha(root.skin.ink, 0.22))
            }
            KitIcon {
                anchors.centerIn: parent
                name: root.icon
                iconSize: 20
                lively: root.lit
                color: root.lit ? root.skin.facing(root.skin.glow) : root.skin.ink
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            x: badge.x + badge.width + (Style.roomy ? 14 : 10)
            width: tail.x - x - 8
            spacing: 1

            KitLabel {
                width: parent.width
                elide: Text.ElideRight
                font.weight: Font.Bold
                color: root.skin.ink
                text: root.name
            }
            KitLabel {
                width: parent.width
                visible: text !== ""
                elide: Text.ElideRight
                font.pixelSize: Style.noteSize
                color: root.lit && !Style.roomy ? root.skin.glow : Style.noteInk
                text: root.note
            }
        }
    }

    Row {
        id: tail
        x: root.width - width - (Style.roomy ? 16 : 10)
        y: (area.height - height) / 2
        spacing: 9
    }

    Column {
        id: drawer
        visible: root.open || root.unfolding > 0
        x: 10
        y: area.height
        width: parent.width - 20
        spacing: 8
    }
}
