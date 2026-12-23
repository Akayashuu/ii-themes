import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "promethee.mark"

        BarMark {
            readonly property var blaze: Style.theme.blaze
            readonly property var guise: Style.theme.guise
            onDrawn: context => {
                if (lit) {
                    for (const [x, tall] of [[centre - 5, 9], [centre, 14], [centre + 5, 10]])
                        flame(context, x, 16, 7, tall + 2 * Math.sin(time * 0.5 + x), [over(blaze[2], 0.9), blaze[3], blaze[4]]);
                }
                const asleep = { "h": blaze[3], "s": blaze[2], "d": blaze[1], "e": blaze[1], "m": blaze[1] };
                const blinking = time % 47 < 2 ? { "e": blaze[1] } : {};
                stamp(context, Style.theme.visage, centre - 7, 4, lit ? Object.assign({}, guise, blinking) : asleep);
            }
        }
    }
}
