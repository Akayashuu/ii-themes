import QtQuick
import qs.modules.kit.core

Rectangle {
    property bool idle: false
    property real turn: 0
    width: 26
    height: 26
    radius: 13
    color: idle ? Style.muted : "#19c37d"
    Blossom {
        anchors.centerIn: parent
        rotation: parent.turn
    }
}
