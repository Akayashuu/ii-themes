import QtQuick
import qs.modules.kit.core

Realm {
    id: root
    property color board: Qt.darker(Qt.tint(Style.card, Qt.alpha(Style.accent, 0.28)), 1.25)
    property color copper: Qt.tint(board, Qt.alpha(Style.accent, 0.55))
    property color resin: "#15171b"
    property color pin: "#c9ccd2"
    property var pulses: [Style.accent, flare, Style.text]
    property var mascot: null
    property var mascotInks: ({})
    property color mascotColor: Style.accent
    property string silkscreen: "II-MACHINES REV 5"
    readonly property int decks: Math.max(1, Math.round(atlas.capacity / 5))
    readonly property int perDeck: Math.ceil(atlas.capacity / decks)
    readonly property bool mirroredDecks: decks === 2
    readonly property real pitch: width * 0.96 / perDeck
    readonly property real breadth: Math.min(pitch - 80 * unit, (height * (mirroredDecks ? 0.25 : 0.84 / decks) - 90 * unit) * aspect * (mirroredDecks ? 1.35 : 1))
    readonly property real tall: breadth / aspect
    readonly property real roof: Math.max(150 * unit, atlas.lift + 34 * unit)
    readonly property rect core: mirroredDecks ? Qt.rect(width / 2 - 190 * unit, height * 0.525 - 128 * unit, 380 * unit, 256 * unit) : Qt.rect(0, 0, 0, 0)
    readonly property var wires: mirroredDecks ? weave() : []
    readonly property var gauges: wires.map(wire => measure(wire.path))

    ground: board
    berth: place => {
        const index = place - atlas.firstPlace;
        const deck = Math.floor(index / perDeck);
        const seat = index % perDeck;
        const middle = width / 2 + (seat - (perDeck - 1) / 2) * pitch;
        const level = mirroredDecks ? (deck ? height - 60 * unit - tall / 2 : roof + tall / 2) : roof - 40 * unit + (height + 20 * unit - roof) * (deck + 0.5) / decks;
        return framed(middle, level, breadth * (place === atlas.current ? 1.05 : 1), 1);
    }

    function weave() {
        const wires = [];
        for (let index = 0; index < atlas.capacity; index++) {
            const deck = Math.floor(index / perDeck);
            const seat = index % perDeck;
            const middle = (perDeck - 1) / 2;
            const side = Math.sign(seat - middle);
            const rank = Math.abs(seat - middle);
            const home = width / 2 + (seat - middle) * pitch;
            const down = deck ? -1 : 1;
            const edge = deck ? height - 60 * unit - tall - 26 * unit : roof + tall + 26 * unit;
            const centre = core.y + core.height / 2;
            for (let strand = -1; strand <= 1; strand++) {
                const place = atlas.firstPlace + index;
                if (!side) {
                    wires.push({ place, path: [[home + strand * 24 * unit, edge], [home + strand * 24 * unit, deck ? core.y + core.height + 14 * unit : core.y - 14 * unit]] });
                    continue;
                }
                const share = (rank - 0.5) / Math.max(1, Math.floor(perDeck / 2));
                const lane = centre - down * (core.height / 2 - 26 * unit) * (1 - share * 0.86) + down * side * strand * 16 * unit;
                const start = home + strand * 24 * unit;
                const cut = 44 * unit;
                wires.push({ place, path: [[start, edge], [start, lane - down * cut], [start - side * cut, lane], [side > 0 ? core.x + core.width + 14 * unit : core.x - 14 * unit, lane]] });
            }
        }
        return wires;
    }

    function measure(path) {
        const marks = [0];
        for (let index = 1; index < path.length; index++)
            marks.push(marks[index - 1] + Math.hypot(path[index][0] - path[index - 1][0], path[index][1] - path[index - 1][1]));
        return marks;
    }

    function rideAt(index, distance) {
        const path = wires[index].path;
        const marks = gauges[index];
        let leg = 1;
        while (leg < marks.length - 1 && marks[leg] < distance)
            leg++;
        const part = Math.max(0, Math.min(1, (distance - marks[leg - 1]) / Math.max(1, marks[leg] - marks[leg - 1])));
        return Qt.point(path[leg - 1][0] + (path[leg][0] - path[leg - 1][0]) * part, path[leg - 1][1] + (path[leg][1] - path[leg - 1][1]) * part);
    }

    Plot {
        look: [root.wires, root.board, root.copper, root.atlas.settled.join()]
        onDrawn: context => {
            paintBlock(context, 0, 0, columns, rows, root.board);
            const faint = Qt.tint(root.board, Qt.alpha(root.copper, 0.32));
            const shade = Qt.darker(root.board, 1.3);
            const boxes = root.places.map(place => {
                const box = root.berth(place);
                return [box.x / grain - 9, box.y / grain - 9, (box.x + box.width) / grain + 9, (box.y + box.height) / grain + 9];
            });
            const strands = [].concat(...root.wires.map(wire => wire.path.slice(1).map((end, leg) => [wire.path[leg], end])));
            const clear = (x, y, wide, tall) => !boxes.some(([left, top, right, bottom]) => x + wide > left && x < right && y + tall > top && y < bottom) && !(x + wide > root.core.x / grain - 14 && x < (root.core.x + root.core.width) / grain + 14 && y + tall > root.core.y / grain - 14 && y < (root.core.y + root.core.height) / grain + 14) && !strands.some(([from, to]) => x + wide + 3 > Math.min(from[0], to[0]) / grain && x - 3 < Math.max(from[0], to[0]) / grain && y + tall + 3 > Math.min(from[1], to[1]) / grain && y - 3 < Math.max(from[1], to[1]) / grain);
            for (let index = 0; index < 70; index++) {
                let x = Math.floor(scatter(index) * columns / 6) * 6;
                let y = Math.floor(scatter(index + 200) * rows / 6) * 6;
                const lean = scatter(index + 400) > 0.5 ? 1 : -1;
                const runs = [12 + Math.floor(scatter(index + 1) * 40), 6 + Math.floor(scatter(index + 2) * 18), 12 + Math.floor(scatter(index + 3) * 50)];
                paintBlock(context, x - 1, y - 1, 3, 3, faint);
                paintBlock(context, x, y, runs[0], 1, faint);
                x += runs[0];
                for (let step = 0; step < runs[1]; step++)
                    paintBlock(context, x++, y += lean, 1, 1, faint);
                paintBlock(context, x, y, runs[2], 1, faint);
                paintBlock(context, x + runs[2] - 1, y - 1, 3, 3, faint);
            }
            for (let index = 0; index < 220; index++) {
                const kind = index % 4;
                const [wide, tall] = [[10, 4], [5, 9], [8, 8], [16, 11]][kind];
                const x = Math.floor(scatter(index + 31) * columns);
                const y = Math.floor(scatter(index + 77) * (rows - 30)) + 26;
                if (x + wide > columns || y + tall > rows - 2 || !clear(x, y, wide, tall))
                    continue;
                boxes.push([x - 3, y - 3, x + wide + 3, y + tall + 3]);
                paintBlock(context, x + 1, y + 1, wide, tall, shade);
                if (kind === 0) {
                    paintBlock(context, x, y, wide, tall, "#c9b48a");
                    paintBlock(context, x, y, 2, tall, root.pin);
                    paintBlock(context, x + 8, y, 2, tall, root.pin);
                    paintBlock(context, x + 3, y, 1, tall, root.pulses[0]);
                    paintBlock(context, x + 5, y, 1, tall, "#8a3a2a");
                } else if (kind === 1) {
                    paintBlock(context, x, y, wide, tall, "#8a6a4a");
                    paintBlock(context, x, y, wide, 2, root.pin);
                    paintBlock(context, x, y + 7, wide, 2, root.pin);
                } else if (kind === 2) {
                    paintDisc(context, x + 4, y + 4, 4, "#2b2f3a");
                    paintDisc(context, x + 4, y + 4, 3, "#aeb4c0");
                    paintBlock(context, x + 2, y + 2, 2, 5, "#5a6070");
                } else {
                    for (let leg = 1; leg < wide; leg += 3)
                        paintBlock(context, x + leg, y - 1, 1, tall + 2, root.pin);
                    paintBlock(context, x, y + 1, wide, tall - 2, root.resin);
                    paintBlock(context, x + 2, y + 3, 2, 1, "#5a6070");
                }
            }
            root.wires.forEach(({ place, path }) => {
                const ink = root.atlas.settled.includes(place) ? root.copper : Qt.tint(root.board, Qt.alpha(root.copper, 0.6));
                path.slice(1).forEach((end, leg) => {
                    const from = path[leg].map(value => Math.round(value / grain));
                    const to = end.map(value => Math.round(value / grain));
                    const steps = Math.max(1, Math.abs(to[0] - from[0]), Math.abs(to[1] - from[1]));
                    for (let step = 0; step <= steps; step++) {
                        const x = Math.round(from[0] + (to[0] - from[0]) * step / steps);
                        const y = Math.round(from[1] + (to[1] - from[1]) * step / steps);
                        paintBlock(context, x, y, 2, 2, ink);
                    }
                });
            });
        }
    }

    Repeater {
        model: Style.animated ? root.wires.length : 0
        delegate: Item {
            id: signalled
            required property int index
            readonly property var wire: root.wires[index]
            readonly property bool settled: root.atlas.settled.includes(wire?.place)
            readonly property bool current: wire?.place === root.atlas.current
            readonly property real span: (root.gauges[index]?.slice(-1)[0] ?? 1) + 60
            readonly property bool inward: index % 2 === 0
            readonly property real run: (tide.beat * (current ? 15 : 9) + index * 97) % span

            visible: settled || current
            z: 20

            Repeater {
                model: signalled.current ? 5 : 3
                delegate: Rectangle {
                    required property int index
                    readonly property real passed: signalled.run - index * 10
                    readonly property point at: signalled.wire ? root.rideAt(signalled.index, signalled.inward ? passed : signalled.span - 60 - passed) : Qt.point(0, 0)
                    visible: passed >= 0 && passed <= signalled.span - 60
                    x: Math.round(at.x / 4) * 4 - 2
                    y: Math.round(at.y / 4) * 4 - 2
                    width: 12
                    height: 12
                    color: root.pulses[signalled.wire.place % root.pulses.length]
                    opacity: 1 - index * 0.18
                }
            }
        }
    }

    Timer {
        id: tide
        property int beat: 0
        running: root.visible && Style.animated
        repeat: true
        interval: 40
        onTriggered: beat++
    }

    Item {
        visible: root.mirroredDecks
        x: root.core.x
        y: root.core.y
        z: 30
        width: root.core.width
        height: root.core.height

        CircuitPins {
            gap: 24 * root.unit
            pin: "#e0b84f"
        }
        Rectangle {
            anchors.fill: parent
            color: root.resin
        }
        Rectangle {
            anchors.fill: parent
            anchors.margins: 14 * root.unit
            color: Qt.tint(root.resin, Qt.alpha(root.flare, 0.14))
            border.width: 4
            border.color: Qt.tint(root.resin, Qt.alpha(root.flare, 0.5))
        }
        Column {
            anchors.centerIn: parent
            spacing: 20 * root.unit

            PixelSprite {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.mascot !== null
                frames: root.mascot ?? [[""]]
                inks: root.mascotInks
                color: root.mascotColor
                highlight: Style.text
                pixelSize: Math.max(2, Math.floor(Math.min(230 * root.unit / Math.max(1, frames[0][0].length), 104 * root.unit / Math.max(1, frames[0].length))))
                interval: 320
            }
            PixelText {
                anchors.horizontalCenter: parent.horizontalCenter
                pixelSize: Math.max(2, Math.round((root.mascot ? 7 : 16) * root.unit))
                text: root.atlas.current
                color: root.flare
            }
        }
    }

    PixelText {
        x: 26 * root.unit
        y: root.height - height - 16 * root.unit
        pixelSize: Math.max(1, Math.round(2.4 * root.unit))
        text: root.silkscreen
        color: Qt.tint(root.board, Qt.alpha(Style.text, 0.5))
    }

    casing: Component {
        Item {
            id: chip
            required property var spot
            readonly property int rim: Math.round((spot.current ? 16 : 12) * root.unit)

            CircuitPins {
                anchors.fill: parent
                anchors.margins: -chip.rim
                gap: 26 * root.unit
                pin: chip.spot.lit ? root.flare : root.pin
            }
            Rectangle {
                anchors.fill: parent
                anchors.margins: -chip.rim
                color: chip.spot.lit ? root.flare : root.resin
            }
            Rectangle {
                anchors.fill: parent
                color: Qt.tint("#0c0d10", Qt.alpha(root.flare, chip.spot.coveted ? 0.3 : 0.05))
            }
            Rectangle {
                x: 14
                y: 14
                visible: !chip.spot.settled
                width: 12
                height: 12
                color: Qt.alpha(root.pin, 0.4)
            }
            AtlasNumber {
                spot: chip.spot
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
