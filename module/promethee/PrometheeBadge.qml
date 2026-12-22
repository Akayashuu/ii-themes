import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.common.widgets
import qs.services

Item {
    id: root
    property bool pressed: false
    property int holdDuration: 550

    implicitWidth: row.implicitWidth + 16
    implicitHeight: Appearance.sizes.barHeight

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: 3
        anchors.bottomMargin: 3
        radius: Appearance.rounding.small
        color: Qt.alpha(glyph.accent, Promethee.running ? 0.14 : 0.06)

        Behavior on color {
            animation: Appearance.animation.elementMoveFast.colorAnimation.createObject(this)
        }
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 5
        scale: root.pressed && Promethee.session ? 0.82 : 1

        Behavior on scale {
            NumberAnimation {
                duration: root.pressed ? root.holdDuration : 160
                easing.type: Easing.OutCubic
            }
        }

        PrometheeGlyph {
            id: glyph
            Layout.alignment: Qt.AlignVCenter
            size: Appearance.font.pixelSize.larger + 6
        }

        StyledText {
            Layout.alignment: Qt.AlignVCenter
            textFormat: Text.PlainText
            font.pixelSize: Appearance.font.pixelSize.small
            font.weight: Promethee.running ? Font.DemiBold : Font.Normal
            color: glyph.accent
            opacity: Promethee.available ? 1 : 0.6
            text: Promethee.summary
        }

        StyledText {
            Layout.alignment: Qt.AlignVCenter
            visible: Promethee.profile !== null
            textFormat: Text.PlainText
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: Appearance.colors.colOnSurfaceVariant
            text: Translation.tr("lv %1").arg(Promethee.profile?.level ?? 0)
        }
    }
}
