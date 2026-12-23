import QtQuick
import qs.modules.common.widgets
import qs.modules.kit.core

MouseArea {
    id: root
    property string icon: ""
    property string text: ""
    property string aside: ""
    property bool lit: false
    property bool slim: false
    readonly property int gutter: Style.roomy ? 48 : 36
    readonly property color face: lit ? Style.skin.facing(Style.skin.glow) : Style.skin.ink

    implicitHeight: Style.controlHeight + (Style.roomy ? 6 : 0)
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    Slab {
        anchors.fill: parent
        opacity: root.lit || root.containsMouse ? 1 : 0
        pressed: root.pressed
        color: root.lit ? Style.skin.glow : Tones.blend(Style.barGround, Style.skin.ink, 0.18)
    }

    KitIcon {
        x: root.slim ? (root.width - width) / 2 : root.gutter / 2 - width / 2
        anchors.verticalCenter: parent.verticalCenter
        name: root.icon
        iconSize: Style.roomy ? 22 : 18
        lively: false
        color: root.face
    }
    KitLabel {
        visible: !root.slim
        x: root.gutter
        width: note.x - x - 8
        anchors.verticalCenter: parent.verticalCenter
        elide: Text.ElideRight
        font.weight: root.lit ? Font.Bold : Font.Medium
        color: root.face
        text: root.text
    }
    KitLabel {
        id: note
        visible: !root.slim && text !== ""
        x: root.width - implicitWidth - (text === "" ? 0 : 10)
        anchors.verticalCenter: parent.verticalCenter
        font.pixelSize: Style.noteSize
        color: root.lit ? root.face : Style.skin.dim
        text: root.aside
    }

    StyledToolTip {
        extraVisibleCondition: root.slim
        text: root.text
    }
}
