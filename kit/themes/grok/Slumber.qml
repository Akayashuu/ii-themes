import QtQuick
import qs.modules.kit.core

World {
    id: root
    required property var crew
    required property var frames
    required property var lander
    required property real pallor
    readonly property int grain: Math.max(3, Math.round(height / 180))
    readonly property real holeX: width * 0.7
    readonly property real holeY: height * 0.42
    readonly property real girth: height * 0.1
    property real phase: 0

    relief: [0.5, 0.42, 0.3, 0.34, 0.4, 0.36, 0.55, 0.6, 0.5, 0.45]
    horizon: height * 0.8
    swing: height * 0.12

    FrameAnimation {
        running: root.visible && Style.animated
        onTriggered: root.phase = (root.phase + frameTime * (0.25 + root.vitals.agitation * 2.6)) % 50000
    }

    PixelScene {
        anchors.fill: parent
        pixelSize: root.grain
        interval: 400
        vitals: root.vitals
        onDrawn: context => paintStars(context, Math.round(columns * 0.9), 11, root.horizon / pixelSize)
    }

    BlackHole {
        anchors.fill: parent
        grain: root.grain
        girth: root.girth
        centre: Qt.vector2d(root.holeX, root.holeY)
        phase: root.phase
        heat: 0.25 + root.vitals.level * 0.75
        ember: root.stormy ? 1 : 0
        pallor: root.pallor
    }

    Repeater {
        model: Math.round(root.vitals.level * 12)
        delegate: Rectangle {
            required property int index
            readonly property real spin: root.phase * 0.9 + index * 2.4
            readonly property real span: root.girth * (2.3 + 0.28 * (index % 4))
            x: root.snap(root.holeX + Math.cos(spin) * span, root.grain)
            y: root.snap(root.holeY + Math.sin(spin) * span * 0.36, root.grain)
            visible: Math.sin(spin) > 0 || Math.abs(Math.cos(spin)) > 0.45
            width: root.grain * 2
            height: width
            color: Style.skin.glow
        }
    }

    PixelScene {
        anchors.fill: parent
        still: true
        pixelSize: root.grain
        vitals: root.vitals
        cue: root.outline
        onDrawn: context => {
            const dusts = [0.62, 0.44, 0.3, 0.2, 0.13, 0.08].map(strength => blend(Style.card, Style.skin.sky, strength));
            for (let x = 0; x < columns; x++) {
                const top = Math.round(root.surfaceAt(x * pixelSize) / pixelSize);
                paintPixels(context, x, top, 1, blend(Style.card, Style.skin.sky, 0.95));
                for (let y = top + 1; y < rows; y++)
                    paintPixels(context, x, y, 1, dusts[Math.min(dusts.length - 1, Math.floor((y - top) / 5 + dither(x, y) * 1.3))]);
            }
            for (let crater = 0; crater < columns / 12; crater++) {
                const middle = Math.floor(scatter(crater + 5) * columns);
                const breadth = 2 + Math.floor(scatter(crater + 40) * 7);
                const line = Math.round(root.surfaceAt(middle * pixelSize) / pixelSize) + 4 + Math.floor(scatter(crater + 90) * 16);
                paintBlock(context, middle - breadth, line, breadth * 2, 1, dusts[5]);
                paintBlock(context, middle - breadth + 1, line + 1, breadth * 2 - 2, 1, dusts[4]);
                paintBlock(context, middle - breadth + 1, line + 2, breadth * 2 - 2, 1, dusts[0]);
            }
        }
    }

    PixelSprite {
        readonly property real plot: root.width * 0.1
        pixelSize: root.grain
        frames: [root.lander]
        inks: ({ "w": root.crew.w, "s": root.crew["#"], "d": Qt.darker(root.crew["#"], 1.6), "k": root.crew.k, "r": root.stormy ? Style.alert : root.beat % 16 < 5 ? root.crew.g : "#4a4a4a" })
        x: root.snap(plot, root.grain)
        y: root.snap(root.surfaceAt(plot + implicitWidth / 2), root.grain) + root.grain - implicitHeight
    }

    Item {
        id: sleeper
        readonly property int grain: root.grain * 2
        readonly property real ground: root.snap(root.surfaceAt(x + width / 2), root.grain) + root.grain
        property real lift: root.vitals.agitation > 0.9 ? root.height * 0.12 : 0
        width: 11 * grain
        height: 10 * grain
        x: root.snap(root.width * 0.26, root.grain)
        y: root.snap(ground - height + (root.asleep ? grain * 1.5 : 0) - lift - (root.asleep ? 0 : 6 * Math.abs(Math.sin(root.beat * 0.35))), root.grain)
        rotation: root.asleep ? -90 : 0

        Behavior on rotation {
            enabled: Style.animated
            NumberAnimation {
                duration: 260
                easing.type: Easing.OutBack
            }
        }
        Behavior on lift {
            enabled: Style.animated
            NumberAnimation {
                duration: 700
                easing.type: Easing.OutCubic
            }
        }

        PixelSprite {
            pixelSize: sleeper.grain
            interval: 420
            frames: root.asleep ? [root.frames[0]] : root.frames
            inks: Object.assign({}, root.crew, { "g": root.asleep ? root.crew.k : root.stormy ? Style.alert : root.crew.g })
        }
    }

    Repeater {
        model: root.asleep ? 3 : 0
        delegate: PixelSprite {
            required property int index
            readonly property real rise: root.wrap(root.beat * 0.02 + index / 3, 1)
            pixelSize: root.grain + index % 2 * 2
            frames: PixelArt.snore
            color: Style.skin.sky
            opacity: Math.sin(rise * Math.PI)
            x: root.snap(sleeper.x - sleeper.width * 0.1 + rise * 60 + 14 * Math.sin(rise * 9), root.grain)
            y: root.snap(sleeper.ground - sleeper.height * 0.8 - rise * root.height * 0.13, root.grain)
        }
    }
}
