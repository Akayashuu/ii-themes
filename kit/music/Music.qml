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
    readonly property MprisPlayer player: MprisController.activePlayer
    readonly property string title: track.title
    readonly property string artist: track.artist
    readonly property string album: track.album
    readonly property string cover: track.cover
    readonly property string source: track.source
    readonly property bool available: track.available
    readonly property bool playing: track.playing
    readonly property real position: track.position
    readonly property real length: track.length
    readonly property bool timed: track.timed
    readonly property real ratio: track.ratio
    readonly property string elapsed: track.elapsed
    readonly property string total: track.total
    readonly property string remaining: track.remaining
    readonly property string stateLabel: track.stateLabel
    readonly property string hint: Lang.tr("Click: player · Middle: pause")
    readonly property var relief: track.relief
    readonly property var vitals: track.vitals
    readonly property var facts: track.facts

    readonly property Track track: Track {
        player: root.player
        watched: root.viewers > 0
    }

    Process {
        running: root.viewers > 0 && root.playing && Style.animated
        command: ["cava", "-p", Qt.resolvedUrl("spectrum.conf").toString().replace("file://", "")]
        onRunningChanged: {
            if (!running)
                root.track.levels = [];
        }
        stdout: SplitParser {
            onRead: line => {
                const levels = line.split(";").filter(value => value !== "").map(value => Number(value) / 100);
                if (levels.length === 24)
                    root.track.levels = levels;
            }
        }
    }
}
