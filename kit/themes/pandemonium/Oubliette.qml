import QtQuick
import qs.modules.kit.core
import qs.modules.kit.overview

Realm {
    id: root
    required property var blaze
    property bool possessed: false
    property string vacancy: Lang.tr("VACANT")
    readonly property int grain: 4
    readonly property int ranks: Math.max(1, Math.round(atlas.capacity / 5))
    readonly property int perRank: Math.ceil(atlas.capacity / ranks)
    readonly property real shore: height - 150 * unit
    readonly property real pitch: width * 0.97 / perRank
    readonly property real ceiling: 128 * unit
    readonly property real storey: (shore - 20 * unit - ceiling) / ranks
    readonly property real breadth: Math.min(pitch - 74 * unit, (storey - 132 * unit) * aspect)
    readonly property int watched: hovering === -1 ? atlas.current : hovering
    readonly property color iron: Qt.tint(blaze[1], Qt.alpha("#8a8088", 0.28))
    property int beat: 0

    ground: blaze[0]
    unfolding: 340
    origin: (place, home) => ({ x: home.x, y: home.y - 320 * unit, width: home.width, height: home.height, depth: home.depth })
    berth: place => {
        const seat = seatOf(place);
        const tall = breadth / aspect;
        const slack = Math.max(0, storey - tall - 118 * unit);
        return framed(width / 2 + (seat.column - (perRank - 1) / 2) * pitch, ceiling + storey * seat.rank + 74 * unit + tall / 2 + slack * [0.15, 0.85, 0.4, 1, 0][(seat.column + seat.rank * 2) % 5], breadth, 1 + seat.rank);
    }

    function seatOf(place) {
        const index = place - atlas.firstPlace;
        return { rank: Math.floor(index / perRank), column: index % perRank };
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
        travel: root.beat * 0.7
        shore: root.shore
        heat: 0.45
    }

    Item {
        width: parent.width
        height: Math.round((root.shore + 26 * root.unit) / root.grain) * root.grain
        clip: true

        Idol {
            width: parent.width
            height: root.height
            blaze: root.blaze
            grain: root.grain
            beat: root.beat
            girth: 200 * root.unit
            centre: Qt.point(root.width / 2, root.shore - 34 * root.unit)
            gaze: Qt.point((root.seatOf(root.watched).column / Math.max(1, root.perRank - 1) - 0.5) * 1.8, -0.7)
            possessed: root.possessed
            waking: root.beat % 89 < 3 ? 0 : 1
            fury: 0.2
            roar: 0.2

            Behavior on gaze {
                enabled: Style.animated
                PropertyAnimation {
                    duration: 320
                    easing.type: Easing.OutCubic
                }
            }
        }
    }

    Plot {
        z: 1
        look: [root.breadth, root.shore, root.atlas.current, root.atlas.settled.join(), root.reveal === 1]
        opacity: root.reveal

        function frameOf(place) {
            const box = root.berth(place);
            const left = Math.round(box.x / grain) - 5;
            const top = Math.round(box.y / grain) - 5;
            const wide = Math.round(box.width / grain) + 10;
            return { left, top, wide, tall: Math.round(box.height / grain) + 10, middle: left + Math.floor(wide / 2) };
        }

        function paintChain(context, x, top, bottom) {
            for (let y = top; y < bottom; y += 7) {
                paintBlock(context, x - 2, y, 5, 5, root.iron);
                paintBlock(context, x - 1, y + 1, 3, 3, root.blaze[0]);
                paintBlock(context, x, y + 4, 1, 4, Qt.lighter(root.iron, 1.5));
            }
        }

        function paintCage(context, frame, current, settled) {
            const { left, top, wide, tall, middle } = frame;
            const iron = current ? root.blaze[3] : root.iron;
            const shine = current ? root.blaze[5] : Qt.lighter(iron, 1.6);
            const shade = current ? root.blaze[2] : Qt.darker(iron, 1.7);
            for (let rib = 0; rib <= 10; rib++) {
                const foot = (rib / 5 - 1) * (wide / 2 - 2);
                for (let step = 0; step <= 120; step++) {
                    const turn = step / 120 * Math.PI / 2;
                    paintBlock(context, middle + Math.round(foot * Math.cos(turn)) - 1, top - Math.round(12 * Math.sin(turn)), 2, 1, rib < 4 ? shine : rib < 7 ? iron : shade);
                }
            }
            paintBlock(context, middle - 4, top - 18, 9, 7, iron);
            paintBlock(context, middle - 2, top - 16, 5, 3, root.blaze[0]);
            paintBlock(context, left, top, wide, tall, iron);
            paintBlock(context, left, top, wide, 1, shine);
            paintBlock(context, left, top, 1, tall, shine);
            paintBlock(context, left + wide - 1, top, 1, tall, shade);
            paintBlock(context, left, top + tall - 1, wide, 1, shade);
            paintBlock(context, left + 4, top + 4, wide - 8, tall - 8, root.blaze[0]);
            for (let rivet = left + 8; rivet < left + wide - 6; rivet += 14) {
                paintBlock(context, rivet, top + 2, 1, 1, shine);
                paintBlock(context, rivet, top + tall - 3, 1, 1, shine);
            }
            for (let fang = left + 3; fang < left + wide - 5; fang += 9) {
                for (let line = 0; line < 5; line++)
                    paintBlock(context, fang + Math.floor(line / 2), top + tall + line, 5 - line, 1, line < 2 ? iron : shade);
            }
            if (settled)
                return;
            for (let bar = left + 12; bar < left + wide - 8; bar += 12) {
                paintBlock(context, bar, top + 4, 2, tall - 8, shade);
                paintBlock(context, bar, top + 4, 1, tall - 8, iron);
            }
        }

        onDrawn: context => {
            for (const place of root.places) {
                const frame = frameOf(place);
                const above = root.seatOf(place).rank > 0 ? frameOf(place - root.perRank) : null;
                paintChain(context, frame.middle, above ? above.top + above.tall : -2, frame.top - 17);
                paintCage(context, frame, place === root.atlas.current, root.atlas.settled.includes(place));
            }
        }
    }

    casing: Component {
        Item {
            id: cell
            required property var spot

            Rectangle {
                anchors.fill: parent
                color: Qt.alpha(root.blaze[3], cell.spot.coveted ? 0.4 : cell.spot.hovered ? 0.22 : 0)
            }
            Rectangle {
                anchors.centerIn: parent
                visible: !cell.spot.settled
                width: Math.round((notice.width + 44 * root.unit) / root.grain) * root.grain
                height: Math.round((notice.height + 36 * root.unit) / root.grain) * root.grain
                color: root.blaze[0]
                border.width: root.grain
                border.color: cell.spot.lit ? root.blaze[4] : root.iron
            }
            Column {
                id: notice
                anchors.centerIn: parent
                visible: !cell.spot.settled
                spacing: 16 * root.unit

                PixelText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    pixelSize: Math.max(3, Math.round(11 * root.unit))
                    text: cell.spot.place
                    color: cell.spot.lit ? root.blaze[5] : root.blaze[4]
                    shade: root.blaze[0]
                }
                PixelText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    pixelSize: Math.max(1, Math.round(3 * root.unit))
                    text: cell.spot.current ? Lang.tr("HERE") : root.vacancy
                    color: Style.skin.dim
                    shade: root.blaze[0]
                }
            }
        }
    }

    cover: Component {
        Item {
            id: lid
            required property var spot

            AtlasTag {
                x: -8
                y: -10
                visible: lid.spot.settled
                place: lid.spot.place
                current: lid.spot.current
            }
        }
    }
}
