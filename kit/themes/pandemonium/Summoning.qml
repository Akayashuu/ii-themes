import QtQuick
import qs.modules.kit.core
import qs.modules.kit.session

Item {
    id: root
    required property var departure
    required property var vitals
    required property var blaze
    property bool possessed: false
    readonly property int grain: Math.max(3, Math.round(height / 270))
    readonly property int side: Math.round(height * 0.125)
    readonly property point heart: Qt.point(width / 2, height * 0.485)
    readonly property real reach: height * 0.285
    readonly property int points: departure.choices.length
    property int beat: 0
    property real doom: departure.leaving ? 1 : 0

    clip: true

    Behavior on doom {
        enabled: Style.animated
        NumberAnimation {
            duration: root.departure.leaving ? root.departure.farewell : 420
            easing.type: root.departure.leaving ? Easing.InCubic : Easing.OutCubic
        }
    }

    function angleOf(place) {
        return (place / points - 0.25) * Math.PI * 2;
    }

    function pointOf(place, distance = reach) {
        const angle = angleOf(place);
        return Qt.point(heart.x + Math.cos(angle) * distance * 1.5, heart.y + Math.sin(angle) * distance);
    }

    Beat {
        running: root.visible
        interval: 90
        onTriggered: root.beat++
    }

    Inferno {
        anchors.fill: parent
        blaze: root.blaze
        grain: root.grain
        beat: root.beat
        travel: root.beat * (0.6 + root.doom * 6)
        shore: root.height * (0.86 - 0.86 * root.doom)
        heat: 0.35 + root.doom * 0.65
    }

    PixelScene {
        anchors.fill: parent
        pixelSize: root.grain
        interval: 120
        opacity: 1 - root.doom
        vitals: root.vitals
        cue: String(root.departure.chosen)
        onDrawn: context => {
            const stroke = (from, to, ink, phase) => {
                const steps = Math.ceil(Math.max(Math.abs(to.x - from.x), Math.abs(to.y - from.y)) / pixelSize);
                for (let step = 0; step <= steps; step++) {
                    const share = step / steps;
                    const spark = wrap(share - time * 0.02 + phase, 1) < 0.08;
                    paintPixels(context, Math.round((from.x + (to.x - from.x) * share) / pixelSize), Math.round((from.y + (to.y - from.y) * share) / pixelSize), spark ? 3 : 2, spark ? root.blaze[5] : ink);
                }
            };
            for (let place = 0; place < root.points; place++) {
                const chosen = place === root.departure.chosen || (place + 3) % root.points === root.departure.chosen;
                stroke(root.pointOf(place), root.pointOf(place + 3), chosen ? root.blaze[4] : root.blaze[3], place / root.points);
            }
            const steps = Math.ceil(root.reach * 9 / pixelSize);
            for (const [distance, ink] of [[1.2, root.blaze[3]], [1.23, root.blaze[2]]]) {
                for (let step = 0; step < steps; step++) {
                    const spot = root.pointOf(step / steps * root.points, root.reach * distance);
                    paintPixels(context, Math.round(spot.x / pixelSize), Math.round(spot.y / pixelSize), 1, ink);
                }
            }
        }
    }

    Idol {
        readonly property real angle: root.angleOf(root.departure.chosen)
        anchors.fill: parent
        blaze: root.blaze
        grain: root.grain
        beat: root.beat
        girth: root.height * (0.105 + 0.75 * Math.pow(root.doom, 2))
        centre: Qt.point(root.heart.x, root.heart.y + root.height * 0.03)
        gaze: Qt.point(Math.cos(angle) * (1 - root.doom), Math.sin(angle) * 0.8 * (1 - root.doom))
        possessed: root.possessed
        waking: root.beat % 83 < 3 ? 0 : 1
        fury: root.vitals.stormy ? 1 : 0.35 + root.doom
        roar: 0.2 + root.doom * 0.8

        Behavior on gaze {
            enabled: Style.animated
            PropertyAnimation {
                duration: 260
                easing.type: Easing.OutCubic
            }
        }
    }

    Repeater {
        model: root.points
        delegate: SessionTile {
            required property int index
            readonly property point spot: root.pointOf(index, root.reach * (1 - root.doom))
            departure: root.departure
            place: index
            stone: root.blaze[1]
            width: root.side
            height: root.side
            x: Math.round(spot.x - width / 2)
            y: Math.round(spot.y - height / 2)
            scale: (chosen ? 1.1 : 0.9) * (1 - root.doom)

            Behavior on scale {
                enabled: Style.animated && !root.departure.leaving
                NumberAnimation {
                    duration: 160
                    easing.type: Easing.OutBack
                }
            }
        }
    }
}
