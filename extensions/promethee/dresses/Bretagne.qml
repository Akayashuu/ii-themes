import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                const turn = time * 0.28;
                if (lit) {
                    const reach = Math.round(Math.cos(turn) * 9);
                    for (let step = 1; step <= Math.abs(reach); step++)
                        paintBlock(context, centre + Math.sign(reach) * (step + 2), 6 - Math.floor(step / 4), 1, 2 + Math.floor(step / 4) * 2, over("#ffe9a0", 0.85 - step * 0.07));
                }
                paintBlock(context, 10, 0, 3, 1, "#d8343f");
                paintBlock(context, 9, 1, 5, 1, "#d8343f");
                paintBlock(context, 8, 2, 7, 2, "#d8343f");
                paintBlock(context, 8, 4, 7, 6, "#2b3a3f");
                paintBlock(context, 9, 4, 5, 6, lit ? "#ffd861" : "#56686d");
                paintBlock(context, 10, 5, 3, 4, lit ? "#fff7d6" : "#6d8085");
                paintBlock(context, 6, 10, 11, 1, "#e9efef");
                for (let line = 0; line < 7; line++)
                    paintBlock(context, 8 - (line > 3 ? 1 : 0), 11 + line, 7 + (line > 3 ? 2 : 0), 1, line % 4 < 2 ? "#f4f7f7" : "#d8343f");
            }
        }
    }
}
