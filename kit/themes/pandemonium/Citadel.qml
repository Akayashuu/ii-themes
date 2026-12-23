import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property var blaze
    required property real shore
    property int grain: 2
    property real throne: width / 2
    property real clearance: width * 0.2
    property real stature: height * 0.3
    property var levelAt: () => 0.5
    property string outline: ""
    property var gates: []
    property bool possessed: false
    readonly property int gateBreadth: 26
    readonly property int gateHeight: Math.round(stature / grain * 0.62)

    PixelScene {
        id: masonry
        anchors.fill: parent
        pixelSize: root.grain
        still: true
        vitals: ({ awake: true, asleep: false, stormy: false, level: 0, agitation: 0 })
        cue: root.outline
        readonly property int quay: Math.round(root.shore / pixelSize)
        readonly property int heart: Math.round(root.throne / pixelSize)

        function statureAt(x) {
            const away = Math.min(1, Math.abs(x - heart) * pixelSize / Math.max(1, root.clearance));
            return root.stature / pixelSize * (0.2 + 0.8 * away * away) * (0.55 + 0.75 * root.levelAt(x * pixelSize));
        }

        function paintLancet(context, x, y, breadth, height, ink) {
            paintBlock(context, x + 1, y, breadth - 2, 1, ink);
            paintBlock(context, x, y + 1, breadth, height - 1, ink);
        }

        function paintSpire(context, middle, base, half, tall, stone, edge) {
            for (let line = 0; line < tall; line++) {
                const reach = Math.floor(half * Math.pow(line / tall, 1.25));
                paintBlock(context, middle - reach, base - tall + line, reach * 2 + 1, 1, stone);
                paintPixels(context, middle > heart ? middle - reach : middle + reach, base - tall + line, 1, edge);
            }
            paintBlock(context, middle, base - tall - 3, 1, 3, edge);
        }

        function paintHorns(context, x, base, breadth, stone) {
            for (let line = 0; line < 8; line++) {
                const inset = Math.round(line * line / 16);
                const thick = line < 4 ? 2 : 1;
                paintBlock(context, x + inset - 1, base - line - 1, thick, 1, stone);
                paintBlock(context, x + breadth - inset - thick + 1, base - line - 1, thick, 1, stone);
            }
        }

        function paintTower(context, x, breadth, height, seed, stone, edge, lamp) {
            const middle = x + Math.floor(breadth / 2);
            const top = quay - height;
            const waist = quay - Math.round(height * 0.62);
            const lit = middle > heart ? -1 : 1;
            for (const side of [-1, 1]) {
                const pier = middle + side * Math.floor(breadth / 2 + 1);
                paintBlock(context, pier - 1, waist, 3, quay - waist, stone);
                paintSpire(context, pier, waist, 1.6, 7, stone, edge);
            }
            paintBlock(context, x + 2, top, breadth - 4, height, stone);
            paintBlock(context, x, waist, breadth, quay - waist, stone);
            paintBlock(context, x + 1, top, breadth - 2, 1, edge);
            paintBlock(context, x, waist, breadth, 1, edge);
            paintBlock(context, lit > 0 ? x + breadth - 3 : x + 2, top, 1, waist - top, edge);
            if (scatter(seed + 3) < 0.7)
                paintSpire(context, middle, top, (breadth - 4) / 2, Math.round(breadth * 1.7), stone, edge);
            else
                paintHorns(context, x + 1, top, breadth - 2, stone);
            if (!lamp)
                return;
            const glow = scatter(seed + 11);
            const upper = Math.min(10, Math.floor((waist - top) * 0.5));
            if (upper > 4)
                paintLancet(context, middle - 1, top + 3, 3, upper, glow < 0.6 ? blaze[4] : blaze[3]);
            const lower = Math.min(16, Math.floor((quay - waist) * 0.45));
            if (lower > 5 && scatter(seed + 17) < 0.75) {
                for (const offset of breadth > 13 ? [-4, 0, 4] : [-2, 2])
                    paintLancet(context, middle + offset - 1, waist + 4 + (offset === 0 ? -1 : 0), 3, lower, scatter(seed + offset + 23) < 0.35 ? blaze[4] : blaze[3]);
            }
        }

        function paintSilo(context, x, breadth, height, seed, stone, edge, lamp) {
            const lid = Math.max(3, Math.round(breadth / 5));
            const drum = lid + 11;
            const decks = Math.max(1, Math.round(height / drum));
            const top = quay - decks * drum;
            const curve = column => Math.round(lid * Math.sqrt(Math.max(0, 1 - Math.pow((column + 0.5) * 2 / breadth - 1, 2))));
            paintBlock(context, x, top + lid, breadth, quay - top - lid, stone);
            for (let column = 0; column < breadth; column++) {
                paintBlock(context, x + column, top + lid - curve(column), 1, curve(column) * 2, blend(stone, edge, 0.55));
                for (let deck = 0; deck < decks; deck++)
                    paintPixels(context, x + column, top + deck * drum + lid + curve(column), 1, edge);
            }
            if (scatter(seed + 3) < 0.6)
                paintHorns(context, x + 1, top + lid - 1, breadth - 2, stone);
            if (!lamp)
                return;
            for (let deck = 0; deck < decks; deck++) {
                for (let light = 3; light < breadth - 3; light += 3) {
                    const glow = scatter(seed * 7 + deck * 13 + light);
                    if (glow > 0.3)
                        paintBlock(context, x + light, top + (deck + 1) * drum - 3, 2, 2, blaze[glow > 0.92 ? 5 : glow > 0.6 ? 4 : 3]);
                }
            }
        }

        function paintRow(context, seed, share, breadth, stone, edge, lamp) {
            for (let x = -6, index = 0; x < columns; index++) {
                const wide = (root.possessed ? breadth * 1.6 : breadth) + 2 * Math.floor(scatter(index + seed) * 4);
                const height = Math.round(statureAt(x + wide / 2) * share * (0.5 + 0.65 * scatter(index * 3 + seed + 1)));
                if (height > 8)
                    (root.possessed ? paintSilo : paintTower)(context, x, wide, height, index + seed, stone, edge, lamp);
                x += wide + Math.floor(scatter(index + seed + 7) * 5);
            }
        }

        function paintGate(context, x, stone, edge) {
            const breadth = root.gateBreadth;
            const left = Math.round(x / pixelSize - breadth / 2);
            const top = quay - root.gateHeight;
            for (const side of [left - 3, left + breadth - 5]) {
                paintBlock(context, side, top - 12, 8, root.gateHeight + 12, stone);
                paintBlock(context, side, top - 12, 8, 1, edge);
                paintBlock(context, side + 7, top - 12, 1, root.gateHeight + 12, edge);
                paintSpire(context, side + 4, top - 12, 4, 15, stone, edge);
                paintLancet(context, side + 2, top - 6, 3, 8, blaze[4]);
            }
            paintBlock(context, left, top, breadth, root.gateHeight, stone);
            paintBlock(context, left, top, breadth, 1, edge);
            paintHorns(context, left + 6, top, breadth - 12, stone);
            paintLancet(context, left + 6, top + 5, breadth - 12, 9, blaze[3]);
            paintLancet(context, left + 8, top + 7, breadth - 16, 7, blaze[5]);
        }

        function paintArcade(context) {
            paintBlock(context, 0, quay - 9, columns, 9, blend(blaze[0], blaze[1], 0.75));
            paintBlock(context, 0, quay - 10, columns, 1, blaze[2]);
            for (let x = 1; x < columns; x += 6) {
                const near = 1 - Math.min(1, Math.abs(x - heart) / (columns * 0.4));
                paintLancet(context, x, quay - 7, 4, 6, scatter(x + 5) < 0.25 + near * 0.7 ? blaze[4] : blaze[3]);
                paintBlock(context, x + 1, quay - 5, 2, 4, scatter(x + 9) < near ? blaze[5] : blaze[4]);
            }
            paintBlock(context, 0, quay - 1, columns, 1, blaze[0]);
        }

        readonly property var blaze: root.blaze

        onDrawn: context => {
            const stone = blend(blaze[0], blaze[1], 0.55);
            paintRow(context, 40, 1.3, 8, blend(blaze[1], blaze[2], 0.4), blend(blaze[1], blaze[2], 0.8), false);
            paintRow(context, 7, 0.85, 10, stone, blaze[2], true);
            for (const gate of root.gates)
                paintGate(context, gate, stone, blaze[2]);
            paintArcade(context);
        }
    }

    Repeater {
        model: root.gates
        delegate: PixelScene {
            required property real modelData
            x: Math.round((modelData / root.grain - 5)) * root.grain
            y: (masonry.quay - root.gateHeight + 13) * root.grain
            width: 10 * root.grain
            height: root.shore - y + 3 * root.grain
            pixelSize: root.grain
            interval: 90
            vitals: masonry.vitals
            onDrawn: context => {
                for (let y = 0; y < rows; y++) {
                    const spread = y > rows - 5 ? 5 : 4;
                    for (let x = 5 - spread; x < 5 + spread; x++) {
                        const flow = Math.sin(x * 2.1 + scatter(x) * 6 + (y - time * 2.2) * (0.16 + 0.05 * scatter(x + 9)));
                        paintPixels(context, x, y, 1, root.blaze[Math.abs(x - 4.5) > 3 ? 3 : flow > 0.45 ? 5 : flow > -0.45 ? 4 : 3]);
                    }
                }
            }
        }
    }
}
