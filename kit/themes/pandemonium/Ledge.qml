import QtQuick
import qs.modules.kit.core

PixelScene {
    id: root
    required property var blaze
    required property var world

    still: true
    vitals: world.vitals
    cue: world.outline

    onDrawn: context => {
        const rocks = [blaze[2], blend(blaze[1], blaze[2], 0.4), blaze[1], blend(blaze[0], blaze[1], 0.5), blaze[0]];
        for (let x = 0; x < columns; x++) {
            const crag = Math.abs(Math.sin(x * 0.29)) * 2 + scatter(Math.floor(x / 4)) * 2;
            const top = Math.round(world.surfaceAt(x * pixelSize) / pixelSize + crag);
            paintBlock(context, x, top, 1, rows + 1 - top, blaze[0]);
            paintPixels(context, x, top, 1, x % 7 < 2 ? blaze[4] : blaze[3]);
            for (let y = top + 1; y < Math.min(rows, top + 26); y++) {
                const layer = Math.floor((y - top) / 5 + dither(x, y) * 1.4);
                if (layer < rocks.length)
                    paintPixels(context, x, y, 1, rocks[layer]);
            }
        }
    }
}
