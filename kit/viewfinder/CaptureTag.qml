import QtQuick
import Quickshell.Widgets
import qs.modules.kit.controls
import qs.modules.kit.core

Slab {
    id: root
    property string text: ""
    property string icon: ""
    property string picture: ""
    property bool wordy: true
    property bool lit: false
    readonly property color face: lit ? Style.skin.facing(Style.skin.glow) : Style.skin.ink

    implicitWidth: line.implicitWidth + 18
    implicitHeight: Math.max(28, line.implicitHeight + 10)
    raised: false
    color: lit ? Style.skin.glow : Style.barGround
    clip: true

    Row {
        id: line
        x: 9
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8

        KitIcon {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.icon !== ""
            name: root.icon
            iconSize: 20
            color: root.face
        }
        IconImage {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.picture !== ""
            implicitSize: 18
            source: root.picture
        }
        KitLabel {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.wordy && root.text !== ""
            font.weight: Font.DemiBold
            color: root.face
            text: root.text
        }
    }

    Behavior on implicitWidth {
        enabled: Style.animated
        NumberAnimation {
            duration: 180
            easing.type: Easing.OutCubic
        }
    }
}
