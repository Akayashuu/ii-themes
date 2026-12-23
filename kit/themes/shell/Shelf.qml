import QtQuick
import Quickshell.Widgets
import qs.modules.common
import qs.modules.kit.core

ClippingRectangle {
    id: shelf
    property string label
    property string figure
    property string icon
    property real ratio: 0
    property bool hot: false
    property color fill: hot ? Appearance.m3colors.m3errorContainer : Appearance.m3colors.m3secondaryContainer
    height: 32
    radius: 16
    color: Style.band

    Rectangle {
        width: parent.width * shelf.ratio
        height: parent.height
        radius: 16
        color: shelf.fill
    }
    IconImage {
        x: 8
        anchors.verticalCenter: parent.verticalCenter
        visible: shelf.icon !== ""
        source: shelf.icon
        implicitSize: 20
    }
    KitLabel {
        x: shelf.icon ? 36 : 14
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - x - tally.width - 24
        elide: Text.ElideRight
        font.pixelSize: 13
        text: shelf.label
    }
    KitLabel {
        id: tally
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        font.pixelSize: 13
        text: shelf.figure
    }
}
