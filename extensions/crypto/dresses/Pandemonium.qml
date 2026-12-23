import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            readonly property var blaze: Style.theme.blaze
            readonly property var horns: [
                "##...............##",
                "##...............##",
                "###.............###",
                "###.............###",
                ".###...........###.",
                ".####.........####.",
                "..####.......####.."
            ]
            onDrawn: context => {
                for (const [x, tall] of [[centre - 4, 6], [centre, 9], [centre + 4, 7]])
                    flame(context, x, middle - 1, 5, tall + 2 * Math.sin(time * 0.6 + x), [over(blaze[2], 0.9), blaze[3], blaze[4]]);
                stamp(context, horns, centre - 9, 0, { "#": blaze[4] });
                disc(context, 7, (distance, angle, x, y) => {
                    if (distance > 6.4)
                        return wrap(angle - time * 0.16, Math.PI * 2) < 0.8 ? blaze[5] : blaze[3];
                    return x + y > 3 + dither(x + 8, y + 8) * 4 ? blaze[3] : blaze[4];
                }, centre, middle + 1);
                engrave(context, blaze[0], centre, middle + 1);
            }
        }
    }
}
