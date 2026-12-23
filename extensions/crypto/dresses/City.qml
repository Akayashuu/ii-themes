import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                const hue = ["#5ee7ff", "#c084ff", "#ff5fa2"][Math.floor(time / 9) % 3];
                disc(context, 8, distance => distance > 7.4 ? hue : distance > 6.4 ? over(hue, 0.35) : over("#1a1030", 0.9));
                for (let step = 0; step < 3; step++)
                    paintPixels(context, centre + Math.round(8 * Math.cos(time * 0.3 - step * 0.13)), middle + Math.round(8 * Math.sin(time * 0.3 - step * 0.13)), 1, "#ffffff");
                engrave(context, "#ffffff");
            }
        }
    }
}
