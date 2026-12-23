import QtQuick
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.kit.core

MouseArea {
    id: root
    required property int index
    required property string fileName
    required property string filePath
    required property bool fileIsDir
    property bool held: false
    readonly property bool worn: filePath === Curator.worn
    readonly property bool pictured: !fileIsDir && Images.isValidImageByName(fileName)

    signal reached()

    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onEntered: reached()
    onClicked: Curator.hang(filePath)

    Slot {
        id: frame
        x: 8
        y: 2
        width: parent.width - 16
        height: parent.height - 30
        name: "gallery.frame"
        given: ({ place: root.index, held: root.held, worn: root.worn })
        fallback: Component {
            GalleryFrame {}
        }
    }

    Loader {
        parent: frame.shown?.opening ?? frame
        anchors.fill: parent
        sourceComponent: root.pictured ? picture : folder
    }

    KitLabel {
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 6
        x: 10
        width: parent.width - 20
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideMiddle
        font.pixelSize: Style.actionSize
        font.weight: root.held ? Font.Bold : Font.Normal
        color: root.held || root.worn ? Style.skin.ink : Style.skin.dim
        text: root.fileName
    }

    Component {
        id: picture
        Rectangle {
            color: Style.card

            GalleryPicture {
                anchors.fill: parent
                sourcePath: root.filePath
            }
        }
    }
    Component {
        id: folder
        Rectangle {
            color: Tones.blend(Style.barGround, Style.skin.ink, 0.12)

            KitIcon {
                anchors.centerIn: parent
                name: root.fileIsDir ? "folder" : "image"
                iconSize: 52
                grain: 6
                color: root.held ? Style.skin.glow : Style.skin.dim
            }
        }
    }
}
