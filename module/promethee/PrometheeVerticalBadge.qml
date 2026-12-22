import QtQuick
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.kit.core

Item {
    id: root
    property bool pressed: false
    property int holdDuration: 550

    implicitWidth: Appearance.sizes.verticalBarWidth
    implicitHeight: column.implicitHeight

    Column {
        id: column
        anchors.centerIn: parent
        spacing: Style.dressed ? 4 : 1
        scale: root.pressed && Promethee.session ? 0.82 : 1

        Behavior on scale {
            NumberAnimation {
                duration: root.pressed ? root.holdDuration : 160
                easing.type: Easing.OutCubic
            }
        }

        Slot {
            id: emblem
            anchors.horizontalCenter: parent.horizontalCenter
            visible: Style.dressed && overridden
            name: "promethee.mark"
            given: ({ lit: Promethee.running, halted: Promethee.paused, progress: Promethee.elapsed % 60 / 60 })
        }

        PrometheeGlyph {
            id: glyph
            anchors.horizontalCenter: parent.horizontalCenter
            visible: !Style.dressed || !emblem.overridden
            size: Style.dressed ? 32 : Appearance.font.pixelSize.large + 8
        }

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: Promethee.available
            textFormat: Text.PlainText
            font.pixelSize: Style.dressed ? 15 : Appearance.font.pixelSize.smaller
            font.weight: Style.dressed ? Font.Bold : Font.Normal
            color: Style.dressed ? Style.skin.ink : glyph.accent
            text: Promethee.formatCompact(Promethee.session ? Promethee.elapsed : Promethee.todaySeconds)
        }
    }
}
