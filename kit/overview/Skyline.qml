import QtQuick
import qs.modules.kit.core

Realm {
    id: root
    property var neon: ["#ff5fa2", "#5ee7ff", "#ffc15e", "#a0ff8a", "#c084ff", "#ff8a5e"]
    property color zenith: "#0b0817"
    property color dusk: "#5b2a63"
    property var walls: ["#1d1730", "#231a38", "#191a33", "#2a1c37"]
    property var haze: ["#33234d", "#3a2652", "#2e2450"]
    property var cars: []
    readonly property int ranks: Math.max(1, Math.round(atlas.capacity / 5))
    readonly property int perRank: Math.ceil(atlas.capacity / ranks)
    readonly property real pitch: width * 0.97 / perRank
    readonly property real street: height - 84 * unit
    readonly property real storey: (street - 120 * unit) / ranks
    readonly property real breadth: Math.min(pitch - 92 * unit, (storey - 150 * unit) * aspect)

    ground: zenith
    unfolding: 320
    origin: (place, home) => ({ x: home.x, y: home.y + 260 * unit, width: home.width, height: home.height, depth: home.depth })
    berth: place => {
        const index = place - atlas.firstPlace;
        const rank = Math.floor(index / perRank);
        const seat = index % perRank;
        const size = breadth * (place === atlas.current ? 1.06 : 1);
        const tall = breadth / aspect;
        const slack = Math.max(0, storey - tall - 96 * unit);
        const middle = width / 2 + (seat - (perRank - 1) / 2) * pitch;
        return framed(middle, 176 * unit + storey * rank + tall / 2 + slack * 0.75 * [0.7, 0.1, 0.9, 0.3, 1][(index * 3 + rank) % 5], size, 1 + rank);
    }

    Plot {
        look: [root.neon, root.street]
        onDrawn: context => {
            const bands = 30;
            for (let y = 0; y < rows; y++) {
                const reach = y / rows * bands * 1.1;
                const inkOfBand = band => blend(root.zenith, root.dusk, Math.min(bands, band) / bands);
                paintPixels(context, 0, y, columns + 1, inkOfBand(Math.floor(reach)));
                for (let x = 0; x < 8; x += 2) {
                    if (Math.floor(reach + dither(x >> 1, y)) === Math.floor(reach))
                        continue;
                    const ink = inkOfBand(Math.floor(reach) + 1);
                    for (let place = x; place < columns; place += 8)
                        paintPixels(context, place, y, 2, ink);
                }
            }
            for (let index = 0; index < 130; index++)
                paintPixels(context, Math.floor(scatter(index) * columns), Math.floor(scatter(index + 300) * rows * 0.4), 1, index % 5 ? "#8a7fb0" : "#ffffff");
            for (let layer = 0; layer < 2; layer++) {
                let x = -4;
                for (let index = 0; x < columns; index++) {
                    const wide = 16 + Math.floor(scatter(index + layer * 90) * 22);
                    const top = Math.round(rows * (0.16 + layer * 0.16 + scatter(index * 3 + layer * 50) * 0.26));
                    const ink = blend(root.zenith, root.haze[(index + layer) % root.haze.length], 0.55 + layer * 0.45);
                    paintBlock(context, x, top, wide, rows - top, ink);
                    for (let floor = top + 4; floor < rows - 4; floor += 5) {
                        for (let pane = x + 3; pane < x + wide - 3; pane += 5) {
                            if (scatter(pane * 7 + floor * 3) > 0.72)
                                paintBlock(context, pane, floor, 2, 2, Qt.alpha("#ffc98a", 0.2 + layer * 0.16));
                        }
                    }
                    x += wide + Math.floor(scatter(index + 17) * 5) - 2;
                }
            }
        }
    }

    Traffic {
        anchors.fill: parent
        cars: root.cars
        neon: root.neon
        lanes: Array.from({ length: root.ranks }, (unused, rank) => 150 * root.unit + root.storey * (rank + 0.62))
    }

    Repeater {
        model: root.ranks
        delegate: Plot {
            id: rank
            required property int index
            z: index * 2 + 1
            look: [root.atlas.settled.join(), root.atlas.current, root.breadth, root.street]
            onDrawn: context => {
                for (const place of root.places) {
                    const box = root.berth(place);
                    if (box.depth !== index + 1)
                        continue;
                    const tone = root.neon[place % root.neon.length];
                    const wall = root.walls[place % root.walls.length];
                    const left = Math.round(box.x / grain) - 7;
                    const wide = Math.round(box.width / grain) + 14;
                    const roof = Math.round(box.y / grain) - 9;
                    const floor = Math.round(root.street / grain);
                    paintBlock(context, left - 1, roof, wide + 2, 2, Qt.lighter(wall, 1.9));
                    paintBlock(context, left, roof + 2, wide, floor - roof - 2, wall);
                    paintBlock(context, left + wide - 4, roof + 2, 4, floor - roof - 2, Qt.darker(wall, 1.35));
                    paintBlock(context, left, roof + 2, 1, floor - roof - 2, Qt.lighter(wall, 1.5));
                    const mast = left + 10 + Math.floor(scatter(place) * (wide - 40));
                    if (place % 3 === 0) {
                        paintBlock(context, mast, roof - 9, 10, 7, "#4a3140");
                        paintBlock(context, mast + 1, roof - 11, 8, 2, "#5e3f4e");
                        paintBlock(context, mast + 1, roof - 2, 1, 2, "#30202c");
                        paintBlock(context, mast + 8, roof - 2, 1, 2, "#30202c");
                    } else {
                        paintBlock(context, mast, roof - 13, 1, 13, Qt.lighter(wall, 2.2));
                        paintBlock(context, mast - 2, roof - 9, 5, 1, Qt.lighter(wall, 2.2));
                        paintBlock(context, mast + 14, roof - 5, 9, 5, Qt.lighter(wall, 1.4));
                    }
                    const settled = root.atlas.settled.includes(place);
                    const base = Math.round((box.y + box.height) / grain) + 8;
                    for (let line = base; line < floor - 3; line += 6) {
                        for (let pane = left + 4; pane < left + wide - 8; pane += 7) {
                            const lit = scatter(pane * 3.7 + line * 1.9 + place) > (settled ? 0.42 : 0.86);
                            paintBlock(context, pane, line, 4, 3, lit ? [tone, "#ffd9a0", "#ffc27a"][Math.floor(scatter(pane + line) * 3)] : Qt.darker(wall, 1.5));
                        }
                    }
                }
                if (index === root.ranks - 1) {
                    const floor = Math.round(root.street / grain);
                    paintBlock(context, 0, floor, columns, rows - floor, "#0d0b16");
                    paintBlock(context, 0, floor, columns, 1, "#4b3d66");
                    for (let x = 0; x < columns; x += 14)
                        paintBlock(context, x, floor + 11, 7, 1, "#c9a24a");
                }
            }
        }
    }

    Traffic {
        anchors.fill: parent
        z: 940
        cars: root.cars
        neon: root.neon
        grounded: true
        lanes: [root.street + 34 * root.unit, root.street + 76 * root.unit]
    }

    casing: Component {
        Item {
            id: billboard
            required property var spot
            readonly property color tone: root.neon[spot.place % root.neon.length]
            readonly property int rim: spot.current ? 10 : 6

            Rectangle {
                anchors.fill: parent
                anchors.margins: -billboard.rim - 10
                color: "transparent"
                border.width: 4
                border.color: Qt.alpha(billboard.tone, billboard.spot.lit ? 0.7 : 0.25)
            }
            Rectangle {
                anchors.fill: parent
                anchors.margins: -billboard.rim
                color: billboard.spot.settled || billboard.spot.lit ? billboard.tone : Qt.darker(billboard.tone, 1.8)
            }
            Rectangle {
                anchors.fill: parent
                color: billboard.spot.coveted ? Qt.darker(billboard.tone, 2.4) : "#0a0812"
            }
            Column {
                anchors.centerIn: parent
                visible: !billboard.spot.settled
                spacing: 18 * root.unit

                PixelText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    pixelSize: Math.max(3, Math.round(11 * root.unit))
                    text: billboard.spot.place
                    color: billboard.tone
                }
                PixelText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    pixelSize: Math.max(1, Math.round(3 * root.unit))
                    text: billboard.spot.current ? Lang.tr("HERE") : Lang.tr("FOR RENT")
                    color: Qt.alpha("#ffffff", 0.75)
                }
            }
        }
    }

    cover: Component {
        Item {
            id: pane
            required property var spot

            AtlasTag {
                x: -8
                y: -10
                visible: pane.spot.settled
                place: pane.spot.place
                current: pane.spot.current
            }
        }
    }
}
