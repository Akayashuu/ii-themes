import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                if (lit) {
                    disc(context, 6, (distance, angle, x, y) => (x + y + time) % 4 === 0 && distance > 3 ? over("#ffd75e", 0.35) : null, centre, 5);
                    flame(context, centre, 8, 4, 8, ["#ff9a3c", "#ffe9a0"]);
                }
                paintBlock(context, 11, 8, 1, 1, "#3a2a20");
                for (let line = 0; line < 7; line++) {
                    for (let x = 0; x < 5; x++)
                        paintPixels(context, 9 + x, 9 + line, 1, (x + line) % 4 < 2 ? "#e23b46" : "#fbf6ea");
                }
                paintBlock(context, 4, 15, 15, 1, "#4fc47f");
                paintBlock(context, 3, 16, 17, 1, "#2f9a5c");
                paintBlock(context, 5, 17, 13, 1, "#4fc47f");
                for (const x of [5, 8, 14, 17])
                    paintPixels(context, x, 16, 1, "#ff5964");
            }
        }
    }
}
