import QtQuick
import qs.modules.common.widgets
import qs.modules.kit.core

MouseArea {
    id: root
    property string icon: ""
    property string text: ""
    property string hint: ""
    property bool lit: false
    property bool lively: lit
    property bool quiet: false
    property color ground: Style.footing
    property color tone: Style.skin.glow
    readonly property bool hovered: containsMouse
    readonly property color face: lit ? Style.skin.facing(tone) : Style.skin.ink

    implicitWidth: line.implicitWidth + (text === "" ? Style.controlHeight - 16 : Style.controlHeight - 10)
    implicitHeight: Style.controlHeight
    opacity: enabled ? 1 : 0.4
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    Slab {
        anchors.fill: parent
        opacity: root.quiet && !root.lit && !root.containsMouse ? 0 : 1
        pressed: root.pressed
        color: root.lit ? root.containsMouse ? Qt.lighter(root.tone, 1.12) : root.tone : Qt.tint(root.ground, Qt.alpha(Style.skin.ink, root.containsMouse ? 0.26 : 0.13))
    }

    Row {
        id: line
        anchors.centerIn: parent
        anchors.verticalCenterOffset: root.pressed ? 1 : 0
        spacing: 7

        KitIcon {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.icon !== ""
            name: root.icon
            iconSize: 18
            lively: root.lively
            color: root.face
        }
        KitLabel {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.text !== ""
            font.pixelSize: Style.actionSize
            font.weight: Font.DemiBold
            color: root.face
            text: root.text
        }
    }

    StyledToolTip {
        extraVisibleCondition: root.hint !== ""
        text: root.hint
    }
}
