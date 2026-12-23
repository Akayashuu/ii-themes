import QtQuick

PixelScene {
    id: root
    required property var windows
    readonly property color ground: Style.barGround
    readonly property var views: windows.map(view => {
        const top = Math.ceil(view.y / pixelSize);
        const height = Math.floor(view.height / pixelSize);
        return { top, height, bottom: top + height, middle: top + Math.floor(height / 2) };
    })
    readonly property var upper: views[0]
    readonly property var lower: views[1]
    property real drift: 0
    readonly property int centre: Math.floor(columns / 2)

    signal settled(var context)

    pixelSize: 2
    interval: 110
    cue: JSON.stringify(windows)
    onAdvanced: drift += 1 + agitation

    function over(ink, strength) {
        return blend(ground, ink, strength);
    }

    function drop(index, speed, seed = 0) {
        const pace = speed * (0.6 + scatter(index + seed + 9) * 0.8);
        return {
            x: Math.floor(scatter(index + seed) * columns),
            y: Math.floor(wrap(scatter(index * 3 + seed + 1) * rows + drift * pace, rows)),
            grain: scatter(index + seed + 5)
        };
    }

    function stamp(context, sprite, x, y, inks) {
        paintSprite(context, sprite, Math.round(x), Math.round(y), inks, inks["#"] ?? "transparent");
    }

    function mirrored(sprite) {
        return sprite.map(row => [...row].reverse().join(""));
    }

    function upright(sprite) {
        return Array.from({ length: sprite[0].length }, (unused, line) => sprite.map(row => row[sprite[0].length - 1 - line]).join(""));
    }

    function patrol(breadth, speed, phase = 0) {
        const span = columns + breadth + 12;
        const place = drift * speed + phase;
        const back = Math.floor(place / span) % 2 === 1;
        const x = wrap(place, span) - breadth - 6;
        return { back, lap: Math.floor(place / span), x: Math.round(back ? columns - x - breadth : x) };
    }

    function sprinkle(context, count, seed, ink, glint) {
        for (let index = 0; index < count; index++) {
            const twinkling = (index * 9 + time) % 50 < 6;
            paintPixels(context, Math.floor(scatter(index + seed) * columns), Math.floor(scatter(index + seed + 60) * rows), 1, twinkling ? glint : ink);
        }
    }

    PixelScene {
        z: -1
        anchors.fill: parent
        still: true
        pixelSize: root.pixelSize
        vitals: root.vitals
        cue: root.cue
        onDrawn: context => root.settled(context)
    }
}
