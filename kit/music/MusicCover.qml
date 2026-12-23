import QtQuick
import Quickshell.Widgets
import qs.modules.kit.core

ClippingRectangle {
    id: root
    property Track track: Music.track
    property int grain: Style.panoramic || Style.pixelated ? 3 : 1
    readonly property bool loaded: art.status === Image.Ready
    color: Style.skin.plate
    border.width: 1
    border.color: Style.skin.edge

    Image {
        id: art
        anchors.fill: parent
        anchors.margins: root.border.width
        source: root.track.cover
        sourceSize: Qt.size(Math.round(root.width / root.grain), Math.round(root.height / root.grain))
        fillMode: Image.PreserveAspectCrop
        smooth: root.grain === 1
        asynchronous: true
        opacity: root.track.playing ? 1 : 0.55
    }
    PixelSprite {
        anchors.centerIn: parent
        visible: !root.loaded
        pixelSize: 3
        color: Style.skin.glow
        frames: PixelArt.note
    }
}
