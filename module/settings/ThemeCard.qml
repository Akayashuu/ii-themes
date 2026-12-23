import QtQuick
import qs.modules.common.widgets
import qs.modules.kit.core
import qs.modules.kit.sidebar

MouseArea {
    id: root
    property string name: ""
    property string label: ""
    property bool lit: false
    property bool drawing: false
    property bool drawn: false
    property alias picture: frame.data
    readonly property color ground: lit ? Style.skin.glow : Qt.tint(Style.barGround, Qt.alpha(Style.skin.ink, containsMouse ? 0.28 : 0.13))
    readonly property color face: lit ? Style.skin.facing(Style.skin.glow) : Style.skin.ink

    signal toggled()

    implicitHeight: frame.height + 36
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    Slab {
        anchors.fill: parent
        pressed: root.pressed
        color: root.ground
    }

    Item {
        id: frame
        x: 5
        y: 5
        width: parent.width - 10
        height: Math.round(width * 9 / 16)
        clip: true
        opacity: root.drawing && !root.drawn ? 0.35 : 1

        Image {
            id: thumb
            anchors.fill: parent
            visible: status === Image.Ready
            asynchronous: true
            mipmap: true
            source: root.name ? Qt.resolvedUrl(`thumbs/${root.name}.png`) : ""
        }
        Loader {
            anchors.fill: parent
            active: thumb.status === Image.Error
            sourceComponent: Swatch {
                theme: Style.load(root.name)
            }
        }
    }

    KitLabel {
        x: 10
        width: parent.width - 20 - (root.drawing ? 26 : 0)
        y: frame.y + frame.height + (parent.height - frame.y - frame.height - height) / 2 - 1
        elide: Text.ElideRight
        font.weight: Font.Bold
        color: root.face
        text: root.label
    }

    SideButton {
        visible: root.drawing
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 3
        implicitWidth: 26
        implicitHeight: 24
        icon: root.drawn ? "check" : "add"
        lit: root.drawn
        hint: root.drawn ? "Retirer du tirage" : "Ajouter au tirage"
        onClicked: root.toggled()
    }
}
