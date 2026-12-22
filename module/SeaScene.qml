import QtQuick

Canvas {
    id: root
    required property bool awake
    required property bool asleep
    required property real level
    required property real agitation
    required property bool stormy
    property int time: 0
    property real swum: 6
    readonly property int pixelSize: 3
    readonly property int columns: Math.ceil(width / pixelSize)
    readonly property int rows: Math.floor(height / pixelSize)
    readonly property int leapEvery: 3
    readonly property color water: asleep ? MachineSettings.muted : stormy ? MachineSettings.alert : MachineSettings.accent
    readonly property var shades: [0.95, 0.62, 0.38, 0.2].map(strength => blend(MachineSettings.card, water, strength))
    readonly property var threshold: [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
    readonly property var stars: [[7, 3], [19, 7], [31, 2], [44, 5], [58, 3], [69, 8], [81, 2], [86, 6]]

    antialiasing: false
    smooth: false

    function blend(base, tint, strength) {
        return Qt.rgba(base.r + (tint.r - base.r) * strength, base.g + (tint.g - base.g) * strength, base.b + (tint.b - base.b) * strength, 1);
    }

    function surfaceAt(x) {
        const calm = rows * (0.62 - 0.36 * Math.max(0, Math.min(1, level)));
        const swell = asleep ? 0.5 : 0.8 + agitation * 2.2;
        return Math.round(calm + swell * (Math.sin(x * 0.13 + time * 0.14) + 0.5 * Math.sin(x * 0.31 - time * 0.21)));
    }

    function shadeAt(x, y, depth) {
        if (depth === 0)
            return 0;
        const shimmer = 0.45 * Math.sin(x * 0.17 + y * 0.6 + time * 0.12);
        const darkness = 0.7 + depth * 0.2 + shimmer;
        const dithered = Math.floor(darkness + threshold[y % 4][x % 4] / 16);
        return Math.max(0, Math.min(shades.length - 1, dithered));
    }

    function paintPixels(context, x, y, count, ink) {
        context.fillStyle = ink;
        context.fillRect(x * pixelSize, y * pixelSize, count * pixelSize, pixelSize);
    }

    function paintSky(context) {
        stars.forEach(([x, y], index) => {
            const twinkling = (time + index * 9) % 40 < 6;
            paintPixels(context, x, y, 1, twinkling ? MachineSettings.text : MachineSettings.track);
        });
    }

    function paintWater(context) {
        const surfaces = Array.from({ length: columns }, (unused, x) => surfaceAt(x));
        for (let y = 0; y < rows; y++) {
            let start = 0;
            let current = -1;
            for (let x = 0; x <= columns; x++) {
                const shade = x < columns && y >= surfaces[x] ? shadeAt(x, y, y - surfaces[x]) : -1;
                if (shade === current)
                    continue;
                if (current >= 0)
                    paintPixels(context, start, y, x - start, shades[current]);
                start = x;
                current = shade;
            }
        }
    }

    function paintOrca(context) {
        const frame = PixelArt.orca[asleep ? 0 : Math.floor(time / 3) % 2];
        const span = columns + frame[0].length;
        const lap = Math.floor(swum / span);
        const x = asleep ? Math.round((columns - frame[0].length) / 2) : Math.floor(swum % span) - frame[0].length;
        const progress = (x - columns * 0.2) / (columns * 0.4);
        const leaping = awake && lap % leapEvery === 0 && progress > 0 && progress < 1;
        const resting = Math.min(rows - frame.length, surfaceAt(x + 12) + (asleep ? -3 : 2));
        const y = Math.max(0, Math.round(resting - (leaping ? Math.sin(progress * Math.PI) * 10 : 0)));
        const inks = { "#": "#1b2430", "w": "#f4f8fb", "s": "#6b7b8d" };
        const outline = blend(MachineSettings.card, MachineSettings.text, 0.45);
        frame.forEach((row, line) => {
            for (let column = 0; column < row.length; column++) {
                if (row[column] === ".")
                    continue;
                const edge = row[column] === "#" && (frame[line - 1]?.[column] ?? ".") === ".";
                paintPixels(context, x + column, y + line, 1, edge ? outline : inks[row[column]]);
            }
        });
        if (asleep)
            paintSnore(context, x + 26, y);
    }

    function paintSnore(context, x, y) {
        const drift = Math.floor(time / 6) % 4;
        ["####", "..#.", ".#..", "####"].forEach((row, line) => {
            for (let column = 0; column < row.length; column++) {
                if (row[column] === "#")
                    paintPixels(context, x + column + drift, y - drift + line, 1, MachineSettings.text);
            }
        });
    }

    onPaint: {
        const context = getContext("2d");
        context.reset();
        paintSky(context);
        paintWater(context);
        if (awake || asleep)
            paintOrca(context);
    }
    onAwakeChanged: requestPaint()
    onAsleepChanged: requestPaint()
    onShadesChanged: requestPaint()
    onLevelChanged: requestPaint()

    Timer {
        running: root.visible && MachineSettings.animated
        repeat: true
        interval: 90
        onTriggered: {
            root.time++;
            root.swum += 0.35 + root.agitation * 1.8;
            root.requestPaint();
        }
    }
}
