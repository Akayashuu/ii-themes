import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                const place = lit ? bounce(time * 1.1, 13) : 6;
                const height = lit ? bounce(time * 0.83 + 4, 14) : 8;
                for (let y = 0; y < 18; y += 3)
                    paintBlock(context, centre, y, 1, 2, over("#ffffff", 0.35));
                paintBlock(context, 1, Math.max(0, Math.min(12, height - 2)), 2, 6, "#ffffff");
                paintBlock(context, 19, Math.max(0, Math.min(12, lit ? height - 2 + Math.round(1.5 * Math.sin(time * 0.3)) : 6)), 2, 6, "#ffffff");
                paintBlock(context, 3 + place, height, 3, 3, "#ffffff");
            }
        }
    }
}
