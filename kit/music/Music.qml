pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import qs.modules.common.functions
import qs.modules.kit.core
import qs.services

Singleton {
    id: root
    property int viewers: 0
    property var levels: []
    readonly property MprisPlayer player: MprisController.activePlayer
    readonly property string title: StringUtils.cleanMusicTitle(player?.trackTitle ?? "")
    readonly property string artist: player?.trackArtist ?? ""
    readonly property string album: player?.trackAlbum ?? ""
    readonly property string cover: player?.trackArtUrl ?? ""
    readonly property string source: capitalised(player?.identity ?? "").replace(/^Mozilla /i, "")
    readonly property bool available: title !== ""
    readonly property bool playing: available && player.isPlaying
    readonly property real position: player?.position ?? 0
    readonly property real length: player?.lengthSupported ? player.length : 0
    readonly property bool timed: available && length > 0 && length < 360000
    readonly property real ratio: timed ? Math.max(0, Math.min(1, position / length)) : 0
    readonly property string elapsed: clock(position)
    readonly property string total: clock(length)
    readonly property string remaining: clock(length - position)
    readonly property string stateLabel: !available ? Lang.tr("Silence") : playing ? Lang.tr("Playing") : Lang.tr("Paused")
    readonly property string hint: Lang.tr("Click: player · Middle: pause")
    readonly property real loudness: Math.round(levels.reduce((sum, level) => sum + level, 0) / Math.max(1, levels.length) * 20) / 20
    readonly property var imprint: Array.from({ length: 24 }, (unused, index) => 0.12 + 0.3 * noise(index))
    readonly property var relief: playing && levels.length > 0 ? levels.map(level => 0.05 + 0.85 * level) : imprint

    readonly property var vitals: ({
        awake: root.playing,
        asleep: !root.playing,
        level: root.timed ? root.ratio : 0.5,
        agitation: root.playing ? 0.2 + root.loudness : 0,
        stormy: false
    })

    readonly property var facts: [
        { icon: "timelapse", label: Lang.tr("Left"), value: timed ? remaining : "" },
        { icon: "album", label: Lang.tr("Album"), value: album },
        { icon: "speaker", label: Lang.tr("Player"), value: source }
    ].filter(fact => fact.value !== "")

    function capitalised(text) {
        return text.charAt(0).toUpperCase() + text.slice(1);
    }

    function noise(index) {
        const seed = Array.from(title).reduce((sum, letter) => (sum * 31 + letter.codePointAt(0)) % 9973, 7);
        const wave = Math.sin((seed + index) * 127.1) * 43758.5453;
        return wave - Math.floor(wave);
    }

    function clock(seconds) {
        const total = Math.max(0, Math.floor(seconds));
        const hours = Math.floor(total / 3600);
        const minutes = Math.floor(total % 3600 / 60);
        const rest = String(total % 60).padStart(2, "0");
        return hours > 0 ? `${hours}:${String(minutes).padStart(2, "0")}:${rest}` : `${minutes}:${rest}`;
    }

    Timer {
        running: root.viewers > 0 && root.playing
        interval: 500
        repeat: true
        triggeredOnStart: true
        onTriggered: root.player?.positionChanged()
    }

    Process {
        running: root.viewers > 0 && root.playing && Style.animated
        command: ["cava", "-p", Qt.resolvedUrl("spectrum.conf").toString().replace("file://", "")]
        onRunningChanged: {
            if (!running)
                root.levels = [];
        }
        stdout: SplitParser {
            onRead: line => {
                const levels = line.split(";").filter(value => value !== "").map(value => Number(value) / 100);
                if (levels.length === 24)
                    root.levels = levels;
            }
        }
    }
}
