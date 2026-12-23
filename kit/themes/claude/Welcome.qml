import QtQuick
import qs.modules.kit.core

Item {
    property string name
    property string figure
    property string remark
    property string status
    property bool resting: false
    property color ink: Style.accent
    property int figureSize: 27
    property real inset: 114
    property var poses: []
    property int stride: 420
    width: parent.width
    height: 100
    Critter {
        x: 16
        anchors.verticalCenter: parent.verticalCenter
        pixelSize: 5
        resting: parent.resting
        interval: stride
        frames: poses
    }
    Column {
        x: 102
        width: parent.width - inset
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2
        KitLabel {
            font.weight: Font.Bold
            text: name
        }
        KitLabel {
            width: parent.width
            elide: Text.ElideRight
            font.pixelSize: figureSize
            font.weight: Font.Bold
            color: resting ? Style.muted : ink
            text: figure
        }
        KitLabel {
            width: parent.width
            elide: Text.ElideRight
            font.pixelSize: 11
            color: Style.muted
            text: remark
        }
    }
    KitLabel {
        anchors.right: parent.right
        anchors.rightMargin: 12
        y: 9
        font.pixelSize: 11
        color: Style.muted
        text: status
    }
}
