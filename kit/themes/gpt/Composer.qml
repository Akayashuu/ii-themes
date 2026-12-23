import QtQuick
import qs.modules.kit.core

Rectangle {
    property string hint
    property string action
    property bool idle: false
    anchors {
        left: parent.left
        right: parent.right
        bottom: parent.bottom
        margins: 14
    }
    height: 44
    radius: 22
    color: "#303030"
    border.width: 1
    border.color: "#3f3f3f"
    KitLabel {
        x: 18
        anchors.verticalCenter: parent.verticalCenter
        color: Style.neutral
        text: hint
    }
    KitLabel {
        anchors.right: send.left
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        color: Style.text
        text: action
    }
    Rectangle {
        id: send
        anchors {
            right: parent.right
            rightMargin: 7
            verticalCenter: parent.verticalCenter
        }
        width: 30
        height: 30
        radius: 15
        color: idle ? Style.muted : "#ffffff"
        KitLabel {
            anchors.centerIn: parent
            font.pixelSize: 16
            font.weight: Font.Bold
            color: "#0d0d0d"
            text: "↑"
        }
    }
}
