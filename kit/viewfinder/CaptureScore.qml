import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property size size

    implicitWidth: figures.implicitWidth + 32
    implicitHeight: figures.implicitHeight + 22

    Bezel {
        anchors.fill: parent
    }
    PixelText {
        id: figures
        anchors.centerIn: parent
        pixelSize: 3
        color: Style.skin.glow
        text: `${root.size.width}x${root.size.height}`
    }
}
