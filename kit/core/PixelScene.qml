import QtQuick

Canvas {
    id: root
    required property var vitals
    property int time: 0
    readonly property bool awake: vitals.awake
    readonly property bool asleep: vitals.asleep
    readonly property bool stormy: vitals.stormy
    readonly property real level: Math.max(0, Math.min(1, vitals.level))
    readonly property real agitation: Math.max(0, Math.min(1, vitals.agitation))
    property int pixelSize: 3
    property bool still: false
    property int interval: 90
    property string cue: ""
    readonly property string gist: [still ? 0 : Math.round(level * 40), awake, asleep, stormy, cue].join()
    readonly property int columns: Math.ceil(width / pixelSize)
    readonly property int rows: Math.floor(height / pixelSize)
    readonly property int summit: Math.max(0, Math.floor(((parent?.concealed ?? 0) - y) / pixelSize))
    readonly property color tint: asleep ? Style.muted : stormy ? Style.alert : Style.accent
    readonly property var threshold: [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]

    signal advanced()
    signal drawn(var context)

    antialiasing: false
    smooth: false

    function blend(base, tone, strength) {
        return Tones.blend(base, tone, strength);
    }

    function faded(ink) {
        return asleep ? Tones.ashen(ink) : ink;
    }

    function wrap(value, span) {
        return ((value % span) + span) % span;
    }

    function bounce(value, span) {
        return span - Math.abs(wrap(value, span * 2) - span);
    }

    function dither(x, y) {
        return threshold[y & 3][x & 3] / 16;
    }

    function scatter(seed) {
        const wave = Math.sin(seed * 127.1 + 311.7) * 43758.5453;
        return wave - Math.floor(wave);
    }

    function eachRun(length, valueAt, visit) {
        let begun = 0;
        let held = valueAt(0);
        for (let place = 1; place <= length; place++) {
            const value = place < length ? valueAt(place) : undefined;
            if (value === held)
                continue;
            visit(begun, place - begun, held);
            begun = place;
            held = value;
        }
    }

    function paintPixels(context, x, y, count, ink) {
        if (y < summit)
            return;
        context.fillStyle = ink;
        context.fillRect(x * pixelSize, y * pixelSize, count * pixelSize, pixelSize);
    }

    function paintBlock(context, x, y, breadth, height, ink) {
        if (y + height < summit)
            return;
        context.fillStyle = ink;
        context.fillRect(Math.round(x) * pixelSize, Math.round(y) * pixelSize, Math.round(breadth) * pixelSize, Math.round(height) * pixelSize);
    }

    function paintStars(context, count, seed, depth = rows, travelled = 0) {
        for (let index = 0; index < count; index++) {
            const x = Math.floor(wrap(scatter(index + seed) * columns - travelled * (1 + index % 3) * 0.4, columns));
            const twinkling = (time + index * 9) % 50 < 6;
            paintPixels(context, x, Math.floor(scatter(index + seed + 60) * depth), 1, twinkling ? Style.text : Style.track);
        }
    }

    function paintDisc(context, centreX, centreY, radius, ink) {
        for (let y = -radius; y <= radius; y++) {
            const half = Math.floor(Math.sqrt(radius * radius + radius * 0.6 - y * y));
            paintPixels(context, centreX - half, centreY + y, half * 2 + 1, ink);
        }
    }

    function inkOf(sprite, line, column, inks, outline) {
        const mark = sprite[line][column];
        if (mark === ".")
            return null;
        const edge = mark === "#" && (sprite[line - 1]?.[column] ?? ".") === ".";
        return edge ? outline : inks[mark] ?? null;
    }

    function paintSprite(context, sprite, x, y, inks, outline = blend(Style.card, Style.text, 0.45)) {
        sprite.forEach((row, line) => eachRun(row.length, column => inkOf(sprite, line, column, inks, outline), (column, breadth, ink) => {
            if (ink !== null)
                paintPixels(context, x + column, y + line, breadth, ink);
        }));
    }

    function paintWater(context, crests, beds, layers) {
        eachRun(columns, x => crests[x] * rows * 2 + beds[x], (x, breadth) => {
            let line = crests[x];
            for (const { ink, depth } of layers) {
                const tall = depth ?? Math.max(1, beds[x] - line);
                paintBlock(context, x, line, breadth, tall, ink);
                line += tall;
            }
        });
    }

    function paintSnore(context, x, y) {
        const drift = Math.floor(time / 6) % 4;
        paintSprite(context, PixelArt.snore[0], x + drift, y - drift, { "#": Style.text }, Style.text);
    }

    onPaint: {
        const context = getContext("2d");
        context.reset();
        drawn(context);
    }
    onVitalsChanged: {
        if (!still && !pace.listening)
            requestPaint();
    }
    onGistChanged: requestPaint()
    onTintChanged: requestPaint()
    onSummitChanged: requestPaint()

    Beat {
        id: pace
        running: root.visible && !root.still && root.summit < root.rows
        interval: root.interval
        onTriggered: {
            root.time++;
            root.advanced();
            root.requestPaint();
        }
    }
}
