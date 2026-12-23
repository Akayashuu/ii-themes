import QtQuick
import qs.modules.kit.core
import qs.modules.kit.music

Grid {
    id: root
    readonly property bool vertical: Style.vertical
    readonly property int face: vertical ? 44 : 30

    columns: vertical ? 1 : 2
    spacing: 4
    horizontalItemAlignment: Grid.AlignHCenter
    verticalItemAlignment: Grid.AlignVCenter

    MusicWidget {
        width: root.vertical ? root.width : implicitWidth
        height: implicitHeight
        upstream: Component {
            Item {
                implicitWidth: sleeve.implicitWidth
                implicitHeight: sleeve.implicitHeight

                Grid {
                    id: sleeve
                    anchors.horizontalCenter: parent.horizontalCenter
                    columns: root.vertical ? 1 : 2
                    rowSpacing: 5
                    columnSpacing: 9
                    verticalItemAlignment: Grid.AlignVCenter

                    MusicCover {
                        width: root.face
                        height: root.face
                        grain: 1
                        radius: Math.min(8, Style.skin.radius)
                    }
                    Column {
                        spacing: 4

                        BarLabel {
                            width: 150
                            visible: !root.vertical
                            elide: Text.ElideRight
                            font.pixelSize: 13
                            text: Music.available ? Music.title : Lang.tr("Nothing playing")
                        }
                        Rectangle {
                            visible: Music.timed
                            width: root.vertical ? root.face : 150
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
    }

    Row {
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
