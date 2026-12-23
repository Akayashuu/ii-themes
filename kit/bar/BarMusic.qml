import QtQuick
import qs.modules.kit.core
import qs.modules.kit.music
import qs.modules.ii.verticalBar

Column {
    id: root
    spacing: 4

    VerticalMedia {
        width: parent.width
        height: implicitHeight
        upstream: Component {
            Item {
                implicitHeight: face.implicitHeight

                Column {
                    id: face
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 5

                    MusicCover {
                        width: 44
                        height: 44
                        grain: 1
                        radius: Math.min(8, Style.skin.radius)
                    }
                    Rectangle {
                        visible: Music.timed
                        width: 44
                        height: 4
                        radius: Style.pixelated ? 0 : 2
                        color: Qt.alpha(Style.skin.ink, 0.2)

                        Rectangle {
                            width: Math.round(parent.width * Music.ratio)
                            height: parent.height
                            radius: parent.radius
                            color: Style.skin.glow
                        }
                    }
                }
            }
        }
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter

        BarButton {
            width: 28
            icon: Music.playing ? "pause" : "play_arrow"
            iconSize: 22
            onClicked: Music.player?.togglePlaying()
        }
        BarButton {
            width: 28
            icon: "skip_next"
            iconSize: 22
            onClicked: Music.player?.next()
        }
    }
}
