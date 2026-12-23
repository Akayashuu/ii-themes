import QtQuick
import qs.modules.common
import qs.modules.common.widgets

Item {
    id: root
    property var coin: null
    property real size: 16

    implicitWidth: root.size
    implicitHeight: root.size

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        visible: image.status !== Image.Ready
        color: root.coin?.color ?? Appearance.colors.colOnSurfaceVariant

        StyledText {
            anchors.centerIn: parent
            textFormat: Text.PlainText
            font.pixelSize: Math.round(root.size * 0.62)
            font.weight: Font.Bold
            color: root.coin?.foreground ?? Appearance.colors.colOnLayer1
            text: root.coin?.glyph ?? ""
        }
    }

    Image {
        id: image
        anchors.fill: parent
        sourceSize.width: Math.round(root.size * 2)
        sourceSize.height: Math.round(root.size * 2)
        fillMode: Image.PreserveAspectFit
        asynchronous: true
        smooth: true
        source: root.coin?.icon ? `file://${root.coin.icon}` : ""
    }
}
