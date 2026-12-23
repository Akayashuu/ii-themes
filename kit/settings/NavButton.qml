import QtQuick
import qs.modules.common.widgets
import qs.modules.kit.core
import qs.modules.kit.sidebar

MouseArea {
    id: root
    property string icon: ""
    property string text: ""
    property bool lit: false
    property bool slim: false
    readonly property color face: lit ? Style.skin.facing(Style.skin.glow) : Style.skin.ink

    implicitHeight: 44
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    Slab {
        anchors.fill: parent
        opacity: root.lit || root.containsMouse ? 1 : 0
        pressed: root.pressed
        color: root.lit ? Style.skin.glow : Outfit.shade(0.18)
    }

    KitIcon {
        x: root.slim ? (root.width - width) / 2 : 24 - width / 2
        anchors.verticalCenter: parent.verticalCenter
        name: root.icon
        iconSize: 22
        lively: false
        color: root.face
    }
    KitLabel {
        visible: !root.slim
        x: 48
        width: parent.width - x - 8
        anchors.verticalCenter: parent.verticalCenter
        elide: Text.ElideRight
        font.weight: root.lit ? Font.Bold : Font.Medium
        color: root.face
        text: root.text
    }

    StyledToolTip {
        extraVisibleCondition: root.slim
        text: root.text
    }
}
