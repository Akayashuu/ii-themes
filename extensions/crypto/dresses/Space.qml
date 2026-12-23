import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                const ring = front => {
                    for (let step = 0; step < 80; step++) {
                        const angle = step / 80 * Math.PI * 2;
                        const gleam = wrap(angle - time * 0.12, Math.PI * 2) < 0.8;
                        if (Math.sin(angle) >= 0 === front)
                            paintPixels(context, centre + Math.round(10.4 * Math.cos(angle)), middle + 1 + Math.round(4.6 * Math.sin(angle) - Math.cos(angle) * 2), 1, gleam ? "#ffffff" : "#c4b5ff");
                    }
                };
                ring(false);
                disc(context, 7, (distance, angle, x, y) => x + y > 5 + dither(x + 8, y + 8) * 3 ? "#7a3f2a" : wrap(y + Math.round(Math.sin(x * 0.4 + time * 0.05)), 5) < 2 ? "#ffb87a" : "#f2935a", centre, middle - 1);
                ring(true);
                engrave(context, "#2a1030", centre, middle - 1);
            }
        }
    }
}
