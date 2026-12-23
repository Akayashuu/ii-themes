import QtQuick
import qs
import qs.modules.kit.core

KitPopup {
    id: root
    slot: "music.popup"
    active: hoverTarget !== null && hoverTarget.containsMouse && !GlobalStates.mediaControlsOpen
    panel: Style.panoramic ? panorama : classic
    onOpened: Music.viewers++
    onClosed: Music.viewers--

    property Component panorama: Component {
        MusicWorld {}
    }

    property Component classic: Component {
        MusicPanel {}
    }
}
