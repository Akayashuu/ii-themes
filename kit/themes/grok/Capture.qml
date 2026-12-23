import QtQuick
import Quickshell.Widgets
import qs.modules.kit.core
import qs.modules.kit.notices

ClippingRectangle {
    id: root
    required property var vitals
    required property string picture
    required property string icon
    required property string summary
    required property real pallor
    property real spin: -2.4
    property real descent: 1
    readonly property real span: 25 + 40 * descent
    readonly property bool near: Math.sin(spin) > 0

    implicitWidth: 86
    implicitHeight: 86
    color: "#000000"

    NumberAnimation on descent {
        from: 1
        to: 0
        duration: 1400
        easing.type: Easing.OutCubic
    }
    NumberAnimation on spin {
        running: Style.animated && root.visible
        from: -2.4
        to: -2.4 + Math.PI * 2
        duration: 9000
        loops: Animation.Infinite
    }

    BlackHole {
        anchors.fill: parent
        grain: 2
        girth: 15
        lean: 0.24
        phase: root.spin * 3
        heat: root.vitals.level
        ember: root.vitals.stormy ? 1 : 0
        pallor: root.pallor
    }
    NoticeIcon {
        x: Math.round((parent.width - width) / 2 + Math.cos(root.spin) * root.span)
        y: Math.round((parent.height - height) / 2 + Math.sin(root.spin) * root.span * 0.75)
        z: root.near ? 1 : -1
        width: 26
        height: 26
        scale: 1 + 0.18 * Math.sin(root.spin)
        picture: root.picture
        icon: root.icon
        summary: root.summary
    }
}
