import QtQuick
import qs
import qs.modules.common
import qs.modules.kit.core

MouseArea {
    id: root
    required property Component upstream

    implicitWidth: face.implicitWidth
    implicitHeight: face.implicitHeight
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton | Qt.BackButton | Qt.ForwardButton
    hoverEnabled: !Config.options.bar.tooltips.clickToShow
    onPressed: event => {
        if (event.button === Qt.LeftButton)
            GlobalStates.mediaControlsOpen = !GlobalStates.mediaControlsOpen;
        else if (event.button === Qt.MiddleButton)
            Music.player?.togglePlaying();
        else if (event.button === Qt.BackButton)
            Music.player?.previous();
        else
            Music.player?.next();
    }

    Slot {
        id: face
        anchors.fill: parent
        enabled: false
        name: "bar.music"
        fallback: root.upstream
        onShownChanged: {
            if (shown && "hoverEnabled" in shown)
                shown.hoverEnabled = false;
        }
    }

    MusicPopup {
        hoverTarget: root
    }
}
