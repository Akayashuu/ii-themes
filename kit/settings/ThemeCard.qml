import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.core
import qs.modules.kit.outfit

MouseArea {
    id: root
    property string name: ""
    property string label: ""
    property bool lit: false
    property bool drawing: false
    property bool drawn: false
    readonly property int rim: 3
    readonly property color ground: lit ? Style.skin.glow : Outfit.shade(containsMouse ? 0.3 : 0.14)
    readonly property color face: lit ? Style.skin.facing(Style.skin.glow) : Style.skin.ink

    signal toggled()

    implicitHeight: frame.height + rim + 50
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    Slab {
        anchors.fill: parent
        pressed: root.pressed
        color: root.ground
    }

    Item {
        id: frame
        x: root.rim
        y: root.rim
        width: parent.width - root.rim * 2
        height: Math.round(width * 9 / 16)
        clip: true
        opacity: root.drawing && !root.drawn ? 0.35 : 1

        Image {
            id: thumb
            anchors.fill: parent
            visible: status === Image.Ready
            asynchronous: true
            mipmap: true
            source: Themes.previewOf(root.name)
        }
        Loader {
            anchors.fill: parent
            active: thumb.status === Image.Null || thumb.status === Image.Error
            sourceComponent: Swatch {
                theme: Themes.load(root.name)
            }
        }
    }

    Item {
        y: frame.y + frame.height
        width: parent.width
        height: parent.height - y

        KitLabel {
            x: 14
            width: parent.width - 28 - (root.drawing || root.lit ? 34 : 0)
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            font.pixelSize: 17
            font.weight: Font.Bold
            color: root.face
            text: root.label
        }
        KitIcon {
            visible: root.lit && !root.drawing
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            name: "check"
            iconSize: 24
            lively: false
            color: root.face
        }
        KitButton {
            visible: root.drawing
            anchors.right: parent.right
            anchors.rightMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: 36
            implicitHeight: 34
            icon: root.drawn ? "check" : "add"
            lit: root.drawn
            hint: root.drawn ? Lang.tr("Take out of the draw") : Lang.tr("Add to the draw")
            onClicked: root.toggled()
        }
    }
}
