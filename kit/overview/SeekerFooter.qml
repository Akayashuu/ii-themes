import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property int count
    readonly property var hints: [[Lang.tr("Enter"), Lang.tr("open")], [Lang.tr("Tab"), Lang.tr("complete")], ["↑ ↓", Lang.tr("choose")], [Lang.tr("Esc"), Lang.tr("close")]]
    readonly property var skin: Style.skin

    implicitHeight: 26

    Rectangle {
        width: parent.width
        height: Style.pixelated ? 3 : 1
        color: Qt.tint(Style.barGround, Qt.alpha(root.skin.ink, 0.13))
    }

    Row {
        x: 8
        anchors.bottom: parent.bottom
        spacing: 16

        Repeater {
            model: root.hints
            delegate: Row {
                required property var modelData
                spacing: 6

                KitLabel {
                    font.pixelSize: 12
                    font.weight: Font.Bold
                    color: root.skin.ink
                    text: parent.modelData[0]
                }
                KitLabel {
                    font.pixelSize: 12
                    color: root.skin.dim
                    text: parent.modelData[1]
                }
            }
        }
    }

    KitLabel {
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.bottom: parent.bottom
        font.pixelSize: 12
        color: root.skin.dim
        text: root.count === 0 ? Lang.tr("No results") : Lang.many(root.count, "%1 result", "%1 results")
    }
}
