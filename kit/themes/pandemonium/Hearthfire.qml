import QtQuick
import qs.modules.kit.core

PixelScene {
    id: root
    required property var blaze
    required property var visage
    required property var guise

    onDrawn: context => {
        for (let x = 0; x < columns; x++) {
            const lick = 0.5 + 0.28 * Math.sin(x * 0.37 + time * 0.4) + 0.22 * Math.sin(x * 0.91 - time * 0.63);
            const tall = asleep ? 1 : Math.round(2 + lick * (4 + level * rows * 0.55));
            for (let y = 0; y < tall; y++)
                paintPixels(context, x, rows - 1 - y, 1, faded(blaze[Math.max(2, 5 - Math.floor(y / tall * 3.6 + dither(x, y) * 0.8))]));
        }
        const middle = Math.round(columns / 2) - 7;
        const shut = { "e": blaze[1], "m": blaze[1] };
        const inks = {};
        for (const part in guise)
            inks[part] = faded(asleep && shut[part] || guise[part]);
        paintSprite(context, visage, middle, 5, inks);
        if (asleep)
            paintSnore(context, middle + 17, 6);
    }
}
