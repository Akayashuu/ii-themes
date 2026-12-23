import QtQuick
import qs.modules.kit.core

Item {
    id: masthead
    property string title: ""
    property string status: ""
    property bool dull: false
    property bool starred: true
    x: 18
    y: 16
    width: parent.width - 36
    height: 26

    Star {
        visible: masthead.starred
        anchors.verticalCenter: parent.verticalCenter
        width: 22
        inks: masthead.dull ? Style.theme.ashes : Style.theme.spectrum
    }
    KitLabel {
        x: 30
        anchors.verticalCenter: parent.verticalCenter
        font.pixelSize: 16
        font.weight: Font.DemiBold
        text: masthead.title
    }
    Rectangle {
        anchors.right: parent.right
        width: condition.implicitWidth + 24
        height: parent.height
        radius: height / 2
        color: Style.skin.plate
        border.width: 1
        border.color: Style.skin.edge

        KitLabel {
            id: condition
            anchors.centerIn: parent
            font.pixelSize: 12
            font.weight: Font.Medium
            color: Style.skin.skyDim
            text: masthead.status
        }
    }
}
