import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.core

Bezel {
    id: root
    required property Track track
    readonly property int margin: 14

    implicitWidth: 420
    implicitHeight: keys.y + keys.height + margin

    Item {
        id: glass
        x: root.margin
        y: root.margin
        width: parent.width - x * 2
        height: 112
        clip: true

        Strand {
            anchors.fill: parent
            grain: 3
            footing: 26
            vitals: root.track.vitals
        }
        PixelText {
            x: 12
            y: 12
            text: root.track.stateLabel
            color: Style.skin.sky
            shade: Style.skin.skyShade
        }
        PixelText {
            anchors.right: parent.right
            anchors.rightMargin: 12
            y: 12
            visible: root.track.timed
            text: root.track.elapsed
            color: Style.skin.glow
            shade: Style.skin.skyShade
        }
        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 40
            color: Qt.alpha(Style.barGround, 0.86)

            MusicTitle {
                x: 12
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - x * 2
                color: Style.skin.ink
                shade: "transparent"
                text: root.track.available ? root.track.title : Lang.tr("Nothing playing")
            }
        }
    }
    Rectangle {
        anchors.fill: glass
        color: "transparent"
        border.width: root.notch || 1
        border.color: Style.skin.edge
    }

    KitGrip {
        id: gauge
        x: root.margin
        anchors.top: glass.bottom
        anchors.topMargin: 12
        width: glass.width
        height: 10
        opacity: root.track.timed ? 1 : 0
        enabled: root.track.seekable
        ratio: root.track.ratio
        onMoved: ratio => root.track.seek(ratio)
    }

    KitLabel {
        x: root.margin
        anchors.verticalCenter: keys.verticalCenter
        width: keys.x - x - 8
        elide: Text.ElideRight
        font.weight: Font.Bold
        color: Style.skin.dim
        text: root.track.artist || root.track.source
    }
    MusicKeys {
        id: keys
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: gauge.bottom
        anchors.topMargin: 12
        rise: 46
        side: 54
        heart: 68
        track: root.track
    }
    MusicExtras {
        anchors.right: parent.right
        anchors.rightMargin: root.margin
        anchors.verticalCenter: keys.verticalCenter
        track: root.track
    }
}
