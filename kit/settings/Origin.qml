import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.modules.kit.core

Panel {
    id: root
    required property string logo
    required property string name
    required property string role
    required property var links

    Row {
        spacing: 20

        IconImage {
            anchors.verticalCenter: parent.verticalCenter
            implicitSize: 64
            source: Quickshell.iconPath(root.logo, true)
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 3

            KitLabel {
                font.pixelSize: 24
                font.weight: Font.Bold
                color: Style.skin.ink
                text: root.name
            }
            KitLabel {
                color: Style.noteInk
                text: root.role
            }
        }
    }
    LinkRow {
        links: root.links
    }
}
