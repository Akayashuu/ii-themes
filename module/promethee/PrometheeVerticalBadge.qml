import QtQuick
import qs.modules.common
import qs.modules.common.widgets

Item {
    id: root
    property bool pressed: false
    property int holdDuration: 550

    implicitWidth: Appearance.sizes.verticalBarWidth
    implicitHeight: column.implicitHeight

    Column {
        id: column
        anchors.centerIn: parent
        spacing: 1
        scale: root.pressed && Promethee.session ? 0.82 : 1

        Behavior on scale {
            NumberAnimation {
                duration: root.pressed ? root.holdDuration : 160
                easing.type: Easing.OutCubic
            }
        }

        PrometheeGlyph {
            id: glyph
            anchors.horizontalCenter: parent.horizontalCenter
            size: Appearance.font.pixelSize.large + 8
        }

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: Promethee.available
            textFormat: Text.PlainText
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: glyph.accent
            text: Promethee.formatCompact(Promethee.session ? Promethee.elapsed : Promethee.todaySeconds)
        }
    }
}
