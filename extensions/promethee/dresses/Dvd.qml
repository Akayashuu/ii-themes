import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                paintBlock(context, 6, 0, 1, 1, "#8d8796");
                paintBlock(context, 7, 1, 1, 1, "#8d8796");
                paintBlock(context, 8, 2, 1, 1, "#8d8796");
                paintBlock(context, 15, 0, 1, 1, "#8d8796");
                paintBlock(context, 14, 1, 1, 1, "#8d8796");
                paintBlock(context, 13, 2, 1, 1, "#8d8796");
                paintBlock(context, 2, 3, 19, 13, "#5a4a3a");
                paintBlock(context, 2, 3, 19, 1, "#7d684f");
                paintBlock(context, 3, 4, 13, 11, "#15121a");
                paintBlock(context, 4, 16, 3, 2, "#3b3026");
                paintBlock(context, 16, 16, 3, 2, "#3b3026");
                paintBlock(context, 17, 5, 3, 2, "#c9bfae");
                paintBlock(context, 17, 8, 3, 2, "#c9bfae");
                paintBlock(context, 18, 12, 1, 1, lit && time % 10 < 6 ? "#ff4658" : "#5a2028");
                if (lit) {
                    const ink = Style.theme.neons[Math.floor(time / 12) % Style.theme.neons.length];
                    for (let line = 0; line < 7; line++)
                        paintBlock(context, 7, 6 + line, 1 + (line < 4 ? line : 6 - line) * 2, 1, ink);
                    paintBlock(context, 3, 4 + Math.floor(time / 2) % 11, 13, 1, over("#ffffff", 0.35));
                } else {
                    paintBlock(context, 7, 9, 5, 1, "#4d4658");
                }
            }
        }
    }
}
