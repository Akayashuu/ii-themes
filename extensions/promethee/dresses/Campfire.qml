import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                if (lit) {
                    flame(context, centre, 11, 11, 13, ["#ff5a1f", "#ff9a3c", "#ffe08a"]);
                    for (let index = 0; index < 4; index++) {
                        const rise = (time + index * 5) % 18;
                        paintPixels(context, centre - 5 + index * 3 + Math.round(Math.sin(time * 0.3 + index)), 11 - rise, 1, "#ffc861");
                    }
                } else {
                    for (let line = 0; line < 8; line++)
                        paintPixels(context, centre + Math.round(Math.sin(line * 0.9) * 1.4), 9 - line, 1, over(Style.text, 0.75 - line * 0.08));
                }
                if (!lit)
                    paintBlock(context, 9, 10, 5, 1, "#ff7a2f");
                paintBlock(context, 7, 11, 9, 2, "#c98a4b");
                paintBlock(context, 8, 13, 7, 1, "#8f5a2d");
                paintBlock(context, 9, 14, 5, 4, "#6e4322");
                paintBlock(context, 10, 14, 1, 4, "#94602f");
            }
        }
    }
}
