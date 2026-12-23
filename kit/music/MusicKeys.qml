import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.core

Row {
    id: root
    required property Track track
    readonly property var player: track.player
    property int rise: 36
    property int side: 44
    property int heart: 60
    property bool quiet: false
    spacing: Style.skin.gap

    KitButton {
        width: root.side
        height: root.rise
        quiet: root.quiet
        enabled: root.player?.canGoPrevious ?? false
        icon: "skip_previous"
        onClicked: root.player.previous()
    }
    KitButton {
        width: root.heart
        height: root.rise
        lit: true
        lively: false
        enabled: root.player?.canTogglePlaying ?? false
        icon: root.track.playing ? "pause" : "play_arrow"
        onClicked: root.player.togglePlaying()
    }
    KitButton {
        width: root.side
        height: root.rise
        quiet: root.quiet
        enabled: root.player?.canGoNext ?? false
        icon: "skip_next"
        onClicked: root.player.next()
    }
}
