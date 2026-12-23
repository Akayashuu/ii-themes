import QtQuick
import qs.modules.kit.core

Rectangle {
    property alias text: words.text
    anchors.right: parent.right
    width: words.implicitWidth + 28
    height: 34
    radius: 17
    color: "#303030"
    KitLabel {
        id: words
        anchors.centerIn: parent
    }
}
