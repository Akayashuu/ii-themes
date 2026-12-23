import QtQuick
import qs.modules.kit.controls

Row {
    id: root
    required property Track track
    readonly property var player: track.player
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
