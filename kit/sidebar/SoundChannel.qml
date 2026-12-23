import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.services
import qs.modules.common.widgets
import qs.modules.kit.controls
import qs.modules.kit.core

Item {
    id: root
    required property var node
    required property string icon
    required property string label
    property bool main: false
    property real peak: 0
    readonly property var skin: Style.skin
    readonly property bool real: node instanceof PwNode
    readonly property real volume: node?.audio?.volume ?? 0
    readonly property bool muted: node?.audio?.muted ?? false
    readonly property string media: node?.properties?.["media.name"] ?? ""
    readonly property int count: 16
    readonly property string picture: {
        if (main)
            return "";
        const wanted = [node?.properties?.["application.icon-name"], node?.properties?.["node.name"], label];
        for (const candidate of wanted) {
            const guess = AppSearch.guessIcon(candidate ?? "");
            if (guess && AppSearch.iconExists(guess))
                return Quickshell.iconPath(guess);
        }
        return "";
    }

    implicitWidth: 78
    implicitHeight: 262

    function aim(position) {
        node.audio.volume = Math.max(0, Math.min(1, 1 - position / track.height));
    }

    PwObjectTracker {
        objects: root.real ? [root.node] : []
    }

    Loader {
        active: root.real && root.visible && Style.animated
        sourceComponent: PwNodePeakMonitor {
            node: root.node
            onPeakChanged: root.peak = Math.max(Math.cbrt(peak), root.peak * 0.86)
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.alpha(root.skin.ink, root.main ? 0.08 : 0)
        radius: Style.pixelated ? 0 : 10
    }

    KitLabel {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 6
        font.weight: Font.Bold
        color: root.muted ? root.skin.dim : root.skin.ink
        text: root.muted ? Lang.tr("Muted") : Lang.percent(Math.round(root.volume * 100))
    }

    Item {
        id: track
        anchors.horizontalCenter: parent.horizontalCenter
        y: 30
        width: 34
        height: root.count * 10 - 2

        Repeater {
            model: root.count
            delegate: Rectangle {
                required property int index
                readonly property real rank: (root.count - index) / root.count
                readonly property bool filled: rank <= root.volume + 0.5 / root.count
                readonly property bool sounding: filled && !root.muted && rank <= root.volume * root.peak
                readonly property color ink: rank > 0.9 ? Style.alert : root.skin.glow
                y: index * 10
                width: track.width
                height: 8
                radius: Style.pixelated ? 0 : 3
                color: !filled || root.muted ? Qt.alpha(root.skin.ink, filled ? 0.32 : 0.13) : sounding || root.peak === 0 ? ink : Qt.alpha(ink, 0.5)
            }
        }
        Slab {
            x: -7
            y: Math.round((1 - Math.min(1, root.volume)) * (track.height - 10)) - 2
            width: track.width + 14
            height: 14
            color: root.skin.ink

            Rectangle {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -1
                width: parent.width - 14
                height: 2
                color: root.skin.facing(root.skin.ink)
            }
        }
    }
    MouseArea {
        anchors.fill: track
        anchors.margins: -8
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        preventStealing: true
        onPressed: event => root.aim(event.y - 8)
        onPositionChanged: event => {
            if (pressed)
                root.aim(event.y - 8);
        }
        onWheel: event => root.node.audio.volume = Math.max(0, Math.min(1, root.volume + Math.sign(event.angleDelta.y) * 0.05))

        StyledToolTip {
            extraVisibleCondition: root.media !== ""
            text: root.media
        }
    }

    KitButton {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 200
        width: 40
        height: 36
        lit: root.main && !root.muted
        icon: root.picture !== "" ? "" : root.muted && !root.main ? "volume_off" : root.muted ? root.icon === "mic" ? "mic_off" : "volume_off" : root.icon
        hint: root.muted ? Lang.tr("Unmute") : Lang.tr("Mute")
        onClicked: root.node.audio.muted = !root.node.audio.muted

        Image {
            anchors.centerIn: parent
            visible: root.picture !== ""
            width: 24
            height: 24
            sourceSize: Qt.size(48, 48)
            opacity: root.muted ? 0.35 : 1
            source: root.picture
        }
    }
    KitLabel {
        y: 242
        width: parent.width - 6
        x: 3
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        font.pixelSize: 11
        color: root.skin.dim
        text: root.label
    }
}
