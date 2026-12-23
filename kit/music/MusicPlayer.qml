import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.core

Panorama {
    id: root
    required property Track track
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
            MusicKeys {
                id: keys
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                track: root.track
            }
            MusicExtras {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                track: root.track
            }
        }
    }
}
