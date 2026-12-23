import QtQuick
import qs.modules.kit.core

Item {
    id: root
    property string text: ""
    property color color: Style.skin.ink
    property int grain: 4

    implicitWidth: Style.pixelated ? pixels.implicitWidth : letters.implicitWidth
    implicitHeight: Style.pixelated ? pixels.implicitHeight : letters.implicitHeight * 0.78

    PixelText {
        id: pixels
        visible: Style.pixelated
        pixelSize: root.grain
        text: root.text
        color: root.color
    }
    BarLabel {
        id: letters
        anchors.verticalCenter: parent.verticalCenter
        visible: !Style.pixelated
        text: root.text
        color: root.color
        font.pixelSize: root.grain * 8
        font.weight: Font.Bold
    }
}
