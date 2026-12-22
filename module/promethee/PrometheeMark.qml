import QtQuick
import QtQuick.Effects
import qs.modules.common.widgets

Item {
    id: root
    property real size: 14
    property color color
    property string substitute: "local_fire_department"

    implicitWidth: size
    implicitHeight: size

    Image {
        id: mark
        anchors.fill: parent
        source: "../../../assets/promethee-mark.png"
        sourceSize.width: 128
        sourceSize.height: 128
        smooth: true
        visible: false
    }

    MultiEffect {
        anchors.fill: mark
        source: mark
        visible: mark.status === Image.Ready
        colorization: 1
        colorizationColor: root.color
        brightness: 1
    }

    MaterialSymbol {
        anchors.centerIn: parent
        visible: mark.status !== Image.Ready
        fill: 1
        iconSize: root.size
        color: root.color
        text: root.substitute
    }
}
