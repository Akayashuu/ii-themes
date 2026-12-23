import QtQuick
import qs.modules.kit.core

PixelScene {
    id: root
    required property var blaze
    readonly property int count: 9
    readonly property int pitch: Math.floor(columns / count)

    pixelSize: 2
    interval: 110

    onDrawn: context => {
        const left = Math.floor((columns - pitch * count) / 2);
        const altar = rows - 4;
        for (let index = 0; index < count; index++) {
            const middle = left + index * pitch + Math.floor(pitch / 2);
            const tall = 10 + Math.round(6 * Math.sin((index + 0.5) / count * Math.PI));
            const share = Math.max(0, Math.min(1, level * count - index));
            const wax = share > 0 ? blend(root.blaze[1], root.blaze[4], 0.45) : root.blaze[1];
            paintBlock(context, middle - 2, altar - tall, 5, tall, wax);
            paintBlock(context, middle - 2, altar - tall, 1, tall, blend(wax, root.blaze[5], 0.25));
            paintBlock(context, middle + 2, altar - tall, 1, tall, blend(wax, root.blaze[0], 0.5));
            paintBlock(context, middle - 3, altar - tall + 1, 1, 2 + index % 4, wax);
            paintBlock(context, middle, altar - tall - 2, 1, 2, root.blaze[2]);
            const flame = Math.round(share * 11);
            for (let line = 0; line < flame; line++) {
                const rise = line / flame;
                const half = Math.round((rise < 0.3 ? 1 + rise * 4 : (1 - rise) * 3.2) * (0.6 + share * 0.5));
                const sway = Math.round(Math.sin(time * 0.6 + index * 1.7 - line * 0.4) * rise * 1.4);
                paintBlock(context, middle - half + sway, altar - tall - 2 - line, half * 2 + 1, 1, stormy ? Style.alert : root.blaze[3]);
                if (half > 0)
                    paintBlock(context, middle - half + 1 + sway, altar - tall - 2 - line, half * 2 - 1, 1, rise < 0.55 ? root.blaze[5] : root.blaze[4]);
            }
        }
        paintBlock(context, 0, altar, columns, 4, root.blaze[1]);
        paintBlock(context, 0, altar, columns, 1, root.blaze[2]);
    }
}
