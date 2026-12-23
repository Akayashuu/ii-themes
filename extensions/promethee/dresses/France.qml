import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                if (lit) {
                    flame(context, centre, 12, 13, 14, ["#ef4135", "#f7f8ff", "#3f66f5"]);
                } else {
                    for (let line = 0; line < 8; line++)
                        paintPixels(context, centre + Math.round(Math.sin(line * 0.9) * 1.4), 11 - line, 1, over(Style.text, 0.75 - line * 0.08));
                }
                paintBlock(context, 5, 12, 13, 1, "#ffd45e");
                paintBlock(context, 6, 13, 11, 1, "#c9992e");
                paintBlock(context, 7, 14, 9, 1, "#ffd45e");
                paintBlock(context, 9, 15, 5, 1, "#c9992e");
                paintBlock(context, 7, 16, 9, 2, "#ffd45e");
            }
        }
    }
}
