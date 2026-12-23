import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.core

Panorama {
    id: root
    required property Track track
    readonly property var player: track.player
    readonly property var skin: Style.skin

    implicitWidth: 420
    implicitHeight: desk.y + desk.implicitHeight + 12
    vitals: track.vitals
    relief: track.relief
    module: "music"

    MusicMarquee {
        width: parent.width
        track: root.track
    }

    Plate {
        id: desk
        x: 12
        y: root.skin.clearing + 14
        width: parent.width - 24
        title: root.track.timed ? root.track.elapsed : Lang.tr("Live")
        aside: root.track.timed ? root.track.total : root.track.source

        KitGrip {
            visible: root.track.timed
            enabled: root.track.seekable
            width: parent.width
            height: 12
            ratio: root.track.ratio
            onMoved: ratio => root.track.seek(ratio)
        }

        Item {
            width: parent.width
            height: 40

            KitLabel {
                anchors.verticalCenter: parent.verticalCenter
                width: (parent.width - keys.width) / 2 - 8
                elide: Text.ElideRight
                font.pixelSize: 11
                color: root.skin.dim
                text: root.track.album || root.track.source
            }
            Row {
                id: keys
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                spacing: root.skin.gap

                KitButton {
                    width: 44
                    height: 36
                    enabled: root.player?.canGoPrevious ?? false
                    icon: "skip_previous"
                    onClicked: root.player.previous()
                }
                KitButton {
                    width: 60
                    height: 36
                    lit: true
                    lively: false
                    enabled: root.player?.canTogglePlaying ?? false
                    icon: root.track.playing ? "pause" : "play_arrow"
                    onClicked: root.player.togglePlaying()
                }
                KitButton {
                    width: 44
                    height: 36
                    enabled: root.player?.canGoNext ?? false
                    icon: "skip_next"
                    onClicked: root.player.next()
                }
            }
            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                KitButton {
                    visible: root.player?.shuffleSupported ?? false
                    width: 36
                    quiet: true
                    lit: root.player?.shuffle ?? false
                    icon: "shuffle"
                    onClicked: root.player.shuffle = !root.player.shuffle
                }
                KitButton {
                    visible: root.player?.canRaise ?? false
                    width: 36
                    quiet: true
                    icon: "open_in_new"
                    onClicked: root.player.raise()
                }
            }
        }
    }
}
