import QtQuick

PixelScene {
    id: root
    property bool lit: true
    property bool halted: false
    property bool alarmed: false
    property real progress: 0
    property string symbol: ""
    property color tone: Style.accent
    readonly property color ground: Style.barGround
    readonly property int centre: 11
    readonly property int middle: 9
    readonly property var glyphs: ({
        BTC: ["..#.#..", "######.", ".##..##", ".##..##", ".#####.", ".##..##", ".##..##", "######.", "..#.#.."],
        ETH: ["...#...", "..###..", ".#####.", "#######", ".#####.", "#..#..#", ".##.##.", "..###..", "...#..."],
        SOL: ["..#####", ".#####.", ".......", "#####..", ".#####.", "..#####", ".......", "..#####", ".#####."]
    })
    readonly property var engraving: glyphs[symbol] ?? initial(symbol)

    implicitWidth: 44
    implicitHeight: 36
    pixelSize: 2
    interval: 130
    still: !lit
    vitals: ({ awake: lit, asleep: !lit, stormy: alarmed, level: 0, agitation: 0 })
    cue: [symbol, tone, ground].join()
    opacity: lit ? 1 : 0.7

    function over(ink, strength) {
        return blend(ground, ink, strength);
    }

    function initial(name) {
        const strokes = PixelFont.columnsOf(name[0] ?? "?");
        return Array.from({ length: 7 }, (unused, line) => strokes.map(bits => bits >> line & 1 ? "#" : ".").join(""));
    }

    function stamp(context, sprite, x, y, inks) {
        paintSprite(context, sprite, Math.round(x), Math.round(y), inks, inks["#"] ?? "transparent");
    }

    function engrave(context, ink, x = centre, y = middle) {
        stamp(context, engraving, x - Math.floor(engraving[0].length / 2), y - Math.floor(engraving.length / 2), { "#": ink });
    }

    function disc(context, radius, inkAt, x = centre, y = middle) {
        for (let down = -radius; down <= radius; down++) {
            for (let across = -radius; across <= radius; across++) {
                const distance = Math.hypot(across, down);
                const ink = distance <= radius + 0.35 ? inkAt(distance, Math.atan2(down, across), across, down) : null;
                if (ink)
                    paintPixels(context, x + across, y + down, 1, ink);
            }
        }
    }

    function flame(context, x, base, breadth, height, inks) {
        inks.forEach((ink, layer) => {
            const tall = Math.round(height * (1 - layer * 0.27));
            for (let line = 0; line < tall; line++) {
                const share = line / tall;
                const girth = share < 0.25 ? 0.65 + share * 1.4 : (1 - share) / 0.75;
                const half = Math.round(breadth / 2 * (1 - layer * 0.28) * girth * (0.88 + 0.12 * Math.sin(time * 1.7 + line * 2)));
                const sway = Math.round(Math.sin(time * 0.9 - line * 0.5) * share * 1.7);
                paintBlock(context, x + sway - half, base - line, half * 2 + 1, 1, ink);
            }
        });
    }

    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        visible: root.halted
        spacing: 2

        Repeater {
            model: 2
            Rectangle {
                width: 4
                height: 12
                color: Style.skin.ink
                border.color: root.ground
            }
        }
    }

    Rectangle {
        anchors.right: parent.right
        visible: root.alarmed
        width: 8
        height: 8
        radius: Style.pixelated ? 0 : 4
        color: Style.skin.alarm
        opacity: root.time % 14 < 7 ? 1 : 0.35
    }
}
