import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                const ring = front => {
                    for (const [reach, tone] of [[10.6, "#d9601f"], [9.4, "#ffd29a"]]) {
                        for (let step = 0; step < 80; step++) {
                            const angle = step / 80 * Math.PI * 2;
                            const gleam = wrap(angle - time * 0.14, Math.PI * 2) < 0.9;
                            if (Math.sin(angle) >= 0 === front)
                                paintPixels(context, centre + Math.round(reach * Math.cos(angle)), middle + 1 + Math.round(reach * 0.38 * Math.sin(angle) - Math.cos(angle) * 2.4), 1, gleam ? "#fff6e8" : front ? tone : over(tone, 0.6));
                        }
                    }
                };
                ring(false);
                disc(context, 7, (distance, angle, x, y) => distance > 6.4 ? "#fff1d6" : x + y > 5 + dither(x + 8, y + 8) * 4 ? "#d9601f" : "#ffa552", centre, middle - 1);
                engrave(context, "#2e1009", centre, middle - 1);
                ring(true);
            }
        }
    }
}
