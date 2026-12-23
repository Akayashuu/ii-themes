import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                const inks = Style.theme.blaze.map(ink => blend(ground, ink, lit ? 1 : 0.75));
                const arc = front => {
                    for (const [reach, warmth] of [[11, 2], [10, 3], [9, 4], [8, 5]]) {
                        for (let step = 0; step < 72; step++) {
                            const angle = step / 72 * Math.PI * 2;
                            if (Math.sin(angle) >= 0 !== front)
                                continue;
                            const swirl = Math.sin(angle * 3 - time * 0.4 + reach) > 0.3 ? 1 : 0;
                            const bulge = front ? 0 : 5.4 * Math.exp(-Math.pow(Math.cos(angle) * reach / 6.5, 2));
                            paintPixels(context, centre + Math.round(reach * Math.cos(angle)), middle + Math.round(reach * 0.2 * Math.sin(angle) - Math.cos(angle) * 2.4 - bulge), 1, inks[Math.max(1, warmth - swirl)]);
                        }
                    }
                };
                disc(context, 7, (distance, angle) => distance > 6.2 ? inks[Math.sin(angle * 2 + time * 0.2) > 0 ? 3 : 2] : null);
                arc(false);
                disc(context, 5, distance => distance > 4.4 ? inks[5] : "#000000");
                arc(true);
            }
        }
    }
}
