import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                const glass = lit ? ["#8ff3e8", "#c9fff8"] : ["#33507a", "#486a96"];
                disc(context, 7, (distance, angle, x, y) => distance > 6.4 ? "#8a5a1e" : x + y < -6 ? "#ffe3a0" : "#d99a3c", centre, 8);
                disc(context, 4, (distance, angle, x, y) => distance > 3.5 ? "#8a5a1e" : x + y < -2 ? glass[1] : glass[0], centre, 8);
                if (lit) {
                    paintBlock(context, 9, 8, 1, 2, "#0a1536");
                    paintBlock(context, 13, 8, 1, 2, "#0a1536");
                }
                paintBlock(context, 6, 14, 11, 1, "#8a5a1e");
                paintBlock(context, 5, 15, 13, 3, "#d99a3c");
                for (const x of [6, 11, 16])
                    paintPixels(context, x, 16, 1, "#ffe3a0");
                paintBlock(context, 3, 6, 1, 5, "#b97d2b");
                paintBlock(context, 19, 6, 1, 5, "#b97d2b");
                if (lit) {
                    for (let index = 0; index < 3; index++) {
                        const rise = (time + index * 6) % 18;
                        paintBlock(context, 19 + Math.round(Math.sin(time * 0.4 + index)), 16 - rise, index === 1 ? 2 : 1, index === 1 ? 2 : 1, "#c9fff8");
                    }
                }
            }
        }
    }
}
