import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.core

Column {
    id: root
    spacing: Style.skin.gap

    Plate {
        width: parent.width
        place: 2

        Column {
            width: parent.width
            spacing: 2

            Repeater {
                model: Curator.folders
                delegate: KitEntry {
                    required property var modelData
                    width: parent?.width ?? 0
                    icon: modelData.icon
                    text: modelData.name
                    lit: Curator.place === modelData.path
                    onClicked: Curator.visit(modelData.path)
                }
            }
        }
    }

    Plate {
        width: parent.width
        place: 3

        KitEntry {
            width: parent.width
            icon: "palette"
            text: Lang.tr("Theme scenery")
            lit: Curator.scenic
            onClicked: Curator.restoreScenery()
        }
        Row {
            id: tools
            width: parent.width
            spacing: 6

            KitButton {
                width: (tools.width - tools.spacing * 3) / 4
                icon: "shuffle"
                hint: Lang.tr("Random picture from this folder")
                onClicked: Curator.surprise()
            }
            KitButton {
                width: (tools.width - tools.spacing * 3) / 4
                icon: Curator.dark ? "dark_mode" : "light_mode"
                hint: Curator.dark ? Lang.tr("Dark colours, click for light ones") : Lang.tr("Light colours, click for dark ones")
                onClicked: Curator.dark = !Curator.dark
            }
            KitButton {
                width: (tools.width - tools.spacing * 3) / 4
                icon: "open_in_new"
                hint: Lang.tr("System file picker\nRight click: always use it")
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: event => Curator.browse(event.button === Qt.RightButton)
            }
            KitButton {
                width: (tools.width - tools.spacing * 3) / 4
                icon: "close"
                hint: Lang.tr("Close")
                onClicked: Curator.close()
            }
        }
    }
}
