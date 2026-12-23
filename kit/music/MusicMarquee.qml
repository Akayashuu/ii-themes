import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property Track track
    readonly property var skin: Style.skin

    implicitHeight: 104

    PixelText {
        x: 15
        y: 15
        text: root.skin.word("music", Lang.tr("Music"))
        color: root.skin.sky
        shade: root.skin.skyShade
    }
    PixelText {
        anchors.right: parent.right
        anchors.rightMargin: 15
        y: 15
        text: root.track.stateLabel
        color: root.track.playing ? root.skin.sky : root.skin.skyDim
        shade: root.skin.skyShade
    }

    MusicCover {
        x: 15
        y: 42
        width: 62
        height: 62
        radius: root.skin.radius / 2
        track: root.track
    }
    MusicTitle {
        x: 90
        y: 46
        width: parent.width - 105
        text: root.track.available ? root.track.title : Lang.tr("Nothing playing")
    }
    KitLabel {
        x: 90
        y: 78
        width: parent.width - 105
        elide: Text.ElideRight
        font.weight: Font.DemiBold
        color: root.skin.sky
        style: Text.Raised
        styleColor: root.skin.skyShade
        text: root.track.artist
    }
}
