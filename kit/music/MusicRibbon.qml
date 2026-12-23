import QtQuick
import qs.modules.kit.core

Rectangle {
    id: root
    required property Track track

    implicitWidth: 420
    implicitHeight: 78
    color: Style.barGround

    MusicCover {
        id: cover
        width: 74
        height: 74
        radius: 0
        border.width: 0
        track: root.track
    }
    Column {
        anchors.left: cover.right
        anchors.leftMargin: 14
        anchors.right: keys.left
        anchors.rightMargin: 10
        anchors.verticalCenter: cover.verticalCenter
        spacing: 3

        KitLabel {
            width: parent.width
            elide: Text.ElideRight
            font.pixelSize: 15
            font.weight: Font.Bold
            color: Style.skin.ink
            text: root.track.available ? root.track.title : Lang.tr("Nothing playing")
        }
        KitLabel {
            width: parent.width
            elide: Text.ElideRight
            color: Style.skin.dim
            text: root.track.artist
        }
        KitLabel {
            font.pixelSize: 11
            color: Style.skin.dim
            text: root.track.timed ? `${root.track.elapsed} / ${root.track.total}` : root.track.source
        }
    }
    MusicKeys {
        id: keys
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: cover.verticalCenter
        spacing: 2
        side: 38
        heart: 44
        quiet: true
        track: root.track
    }

    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 4
        color: Qt.alpha(Style.skin.glow, 0.28)

        Rectangle {
            width: parent.width * root.track.ratio
            height: parent.height
            color: Style.skin.glow
        }
    }
    MouseArea {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 12
        enabled: root.track.seekable
        cursorShape: Qt.PointingHandCursor
        onPressed: event => root.track.seek(event.x / width)
    }
}
