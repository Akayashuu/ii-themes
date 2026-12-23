import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                for (let line = 0; line < 3; line++) {
                    for (let column = 0; column < 3; column++) {
                        const lively = (column + line * 3 + Math.floor(time / 5)) % 14 === 0;
                        const x = 2 + column * 6;
                        const y = line * 6;
                        paintBlock(context, x, y, 6, 6, "#a8851a");
                        paintBlock(context, x, y, 5, 5, "#fff2a8");
                        paintBlock(context, x + 1, y + 1, 4, 4, lively ? "#fff2a8" : "#f5d547");
                    }
                }
                engrave(context, "#3a2600", centre, 9);
            }
        }
    }
}
