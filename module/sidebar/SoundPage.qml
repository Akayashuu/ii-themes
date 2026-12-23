import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.kit.core

SidePage {
    id: root
    required property bool isSink
    property var apps: isSink ? Audio.outputAppNodes : Audio.inputAppNodes.filter(node => node.name !== meterName)
    property var devices: isSink ? Audio.outputDevices : Audio.inputDevices
    property var current: isSink ? Pipewire.defaultAudioSink : Pipewire.defaultAudioSource
    readonly property string meterName: "quickshell"
    readonly property real loudness: current?.audio?.volume ?? 0
    readonly property bool muted: current?.audio?.muted ?? true

    title: isSink ? "Son" : "Micro"
    status: !current ? "Aucun appareil" : muted ? "Coupé" : `Volume ${Math.round(loudness * 100)} %`
    program: Config.options.apps.volumeMixer

    function choose(device) {
        if (isSink)
            Audio.setDefaultSink(device);
        else
            Audio.setDefaultSource(device);
    }

    PwObjectTracker {
        objects: root.devices.filter(device => device instanceof PwNode)
    }

    Plate {
        width: parent.width

        StyledFlickable {
            id: shelf
            readonly property int channels: root.apps.length + 1
            readonly property real share: Math.floor((width - desk.spacing * (channels - 1)) / channels)
            readonly property real channelWidth: share >= 62 ? Math.min(78, share) : 78
            width: parent.width
            height: desk.implicitHeight
            contentWidth: desk.implicitWidth
            clip: true
            flickableDirection: Flickable.HorizontalFlick

            Row {
                id: desk
                spacing: 4

                SoundChannel {
                    width: shelf.channelWidth
                    visible: root.current !== null
                    node: root.current
                    icon: root.isSink ? "volume_up" : "mic"
                    label: "Général"
                    main: true
                }
                Repeater {
                    model: ScriptModel {
                        values: root.apps
                    }
                    delegate: SoundChannel {
                        required property var modelData
                        width: shelf.channelWidth
                        node: modelData
                        icon: root.isSink ? "music_note" : "mic"
                        label: Audio.appNodeDisplayName(modelData)
                    }
                }
            }
        }
        KitLabel {
            visible: root.apps.length === 0
            color: root.skin.dim
            text: root.isSink ? "Aucune application ne joue de son" : "Aucune application n'écoute le micro"
        }
    }

    Plate {
        width: parent.width
        title: root.isSink ? "Sortie" : "Entrée"
        aside: root.devices.length > 1 ? "Cliquer pour basculer" : ""

        Repeater {
            model: ScriptModel {
                values: root.devices
            }
            delegate: SideRow {
                required property var modelData
                icon: root.isSink ? "speaker" : "mic"
                name: Audio.friendlyDeviceName(modelData)
                note: lit ? "Utilisé en ce moment" : ""
                lit: modelData === root.current
                onClicked: root.choose(modelData)
            }
        }
    }
}
