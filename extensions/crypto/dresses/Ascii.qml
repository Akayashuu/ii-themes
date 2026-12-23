import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                const shut = time % 70 > 64 ? 1 : 0;
                disc(context, 7, (distance, angle, x, y) => distance > 6.4 ? "#8fb9c9" : x + y < -7 ? "#ffffff" : distance > 5 && x + y > 5 ? "#b9d6e2" : "#eef8fc", centre, 7 + shut);
                engrave(context, "#0b4a66", centre, 7 + shut);
                for (let line = 0; line < 5; line++) {
                    const half = 10 - Math.floor(line * line * 0.4);
                    for (let x = -half; x <= half; x++)
                        paintPixels(context, centre + x, 13 + line, 1, line === 0 && x % 4 === 0 ? ground : (x + 12) % 4 === 0 ? "#c9506f" : "#ff8fa8");
                }
            }
        }
    }
}
