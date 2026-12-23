import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                const embers = ["#8a3b1f", "#df633a", "#ff9a5a"];
                for (let step = 0; step < 9; step++) {
                    const angle = -Math.PI * (0.1 + step / 8 * 0.8);
                    flame(context, centre + Math.round(8 * Math.cos(angle)), middle + Math.round(8 * Math.sin(angle)) + 3, 3, 5 + (time + step * 3) % 4, embers);
                }
                disc(context, 7, (distance, angle, x, y) => distance > 6.4 ? "#ffb27a" : x + y > 4 + dither(x + 8, y + 8) * 4 ? "#a8431f" : "#df633a", centre, middle + 1);
                engrave(context, "#fff1e4", centre, middle + 1);
            }
        }
    }
}
