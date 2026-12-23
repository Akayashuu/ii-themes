import QtQuick
import qs.modules.kit.core
import qs.modules.kit.session

Item {
    id: root
    required property var departure
    required property var vitals
    required property var crew
    required property var frames
    required property real pallor
    readonly property int grain: Math.max(3, Math.round(height / 270))
    readonly property int side: Math.round(height * 0.135)
    readonly property real holeX: Math.round(width / 2)
    readonly property real holeY: Math.round(height * 0.44)
    readonly property real step: Math.PI * 2 / departure.choices.length
    property real phase: 0
    property real aim: 0
    property real turn: aim
    property real doom: departure.leaving ? 1 : 0
    readonly property real grip: 1 - doom
    readonly property real twist: doom * doom * 7

    clip: true

    Behavior on turn {
        enabled: Style.animated
        NumberAnimation {
            duration: 340
            easing.type: Easing.OutCubic
        }
    }
    Behavior on doom {
        enabled: Style.animated
        NumberAnimation {
            duration: root.departure.leaving ? root.departure.farewell : 420
            easing.type: root.departure.leaving ? Easing.InCubic : Easing.OutCubic
        }
    }

    Connections {
        target: root.departure
        function onSteered(steps) {
            root.aim += steps;
        }
    }

    FrameAnimation {
        running: root.visible && Style.animated
        onTriggered: root.phase = (root.phase + frameTime * (0.6 + root.doom * 9)) % 50000
    }

    PixelScene {
        anchors.fill: parent
        pixelSize: root.grain
        interval: 400
        opacity: root.grip
        vitals: root.vitals
        onDrawn: context => paintStars(context, Math.round(columns * 0.8), 11)
    }

    BlackHole {
        anchors.fill: parent
        grain: root.grain
        girth: root.height * (0.105 + 0.9 * Math.pow(root.doom, 3))
        centre: Qt.vector2d(root.holeX, root.holeY)
        phase: root.phase
        heat: 0.55 + 0.45 * root.doom
        ember: root.vitals.stormy ? 1 : 0
        pallor: root.pallor
    }

    Repeater {
        model: 26
        delegate: Rectangle {
            required property int index
            readonly property real fall: (root.phase * (0.05 + 0.02 * (index % 3)) + index / 26) % 1
            readonly property real spin: fall * 7 + index * 2.4
            readonly property real span: root.height * (0.14 + 0.62 * Math.pow(1 - fall, 0.8)) * (0.2 + 0.8 * root.grip)
            x: Math.round((root.holeX + Math.cos(spin) * span * 1.25) / root.grain) * root.grain
            y: Math.round((root.holeY + Math.sin(spin) * span * 0.42) / root.grain) * root.grain
            visible: Math.sin(spin) > 0 || span > root.height * 0.3
            width: root.grain * (index % 3 ? 1 : 2)
            height: root.grain
            color: index % 2 ? Style.skin.sky : Style.skin.skyDim
        }
    }

    PixelSprite {
        readonly property real spin: root.phase * 0.12 + 2.6 + root.twist
        readonly property real span: root.height * 0.7 * root.grip
        pixelSize: root.grain
        interval: 700
        frames: root.frames
        inks: root.crew
        rotation: (root?.twist ?? 0) * 50
        scale: 0.2 + 0.8 * root.grip
        x: root.holeX + Math.cos(spin) * span - width / 2
        y: root.holeY + Math.sin(spin) * span * 0.35 - height / 2
        z: Math.sin(spin) > 0 ? 1 : -1
    }

    Repeater {
        model: root.departure.choices.length
        delegate: SessionTile {
            required property int index
            readonly property real spin: Math.PI / 2 + (root.turn - index) * root.step + root.twist
            readonly property real nearness: (Math.sin(spin) + 1) / 2
            departure: root.departure
            place: index
            width: root.side
            height: root.side
            x: Math.round(root.holeX + Math.cos(spin) * root.width * 0.33 * root.grip - width / 2)
            y: Math.round(root.holeY + Math.sin(spin) * root.height * 0.25 * root.grip - height / 2)
            z: nearness > 0.45 ? 2 + nearness : -1 + nearness
            scale: (0.55 + 0.45 * nearness) * Math.pow(root.grip, 0.6)
            rotation: (root?.twist ?? 0) * (chosen ? 25 : 60)
            opacity: 0.45 + 0.55 * nearness
        }
    }
}
