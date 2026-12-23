import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property Track track

    implicitWidth: 420
    implicitHeight: controls.y + controls.height

    component Island: Rectangle {
        radius: Style.skin.radius
        color: Style.barGround
        border.width: Math.max(1, Style.skin.border)
        border.color: Style.skin.edge
    }
    component Line: KitLabel {
        width: parent.width
        elide: Text.ElideRight
        color: Style.skin.dim
    }

    Island {
        id: sleeve
        width: parent.width
        height: 108

        MusicCover {
            id: cover
            x: 12
            y: 12
            width: 84
            height: 84
            radius: Math.max(0, Style.skin.radius - 6)
            track: root.track
        }
        Column {
            anchors.left: cover.right
            anchors.leftMargin: 16
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            spacing: 5

            Line {
                font.pixelSize: 18
                font.weight: Font.Bold
                color: Style.skin.ink
                text: root.track.available ? root.track.title : Lang.tr("Nothing playing")
            }
            Line {
                font.pixelSize: 14
                color: Style.skin.glow
                text: root.track.artist
            }
            Line {
                text: root.track.album || root.track.source
            }
        }
    }
    Island {
        id: controls
        y: sleeve.height + 8
        width: keys.implicitWidth + 20
        height: 56

        MusicKeys {
            id: keys
            anchors.centerIn: parent
            quiet: true
            track: root.track
        }
    }
    Island {
        x: controls.width + 8
        y: controls.y
        width: parent.width - x
        height: controls.height

        MusicGauge {
            anchors.left: parent.left
            anchors.leftMargin: 16
            anchors.right: extras.left
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            track: root.track
        }
        MusicExtras {
            id: extras
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            track: root.track
        }
    }
}
