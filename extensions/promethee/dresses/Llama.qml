import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                disc(context, 9, (distance, angle) => {
                    const ray = Math.cos(angle * 8 + (lit ? time * 0.06 : 0));
                    return distance > 6.4 && ray > 0.2 && distance < 7.4 + ray * 1.8 ? (lit ? "#ff9a3c" : "#a07a55") : null;
                });
                disc(context, 6, distance => distance > 5.4 ? "#c98a1e" : lit ? "#ffd75e" : "#c9ae72");
                const wink = lit && time % 34 > 2;
                for (const x of [8, 13])
                    paintBlock(context, x, wink ? 7 : 8, 2, wink ? 2 : 1, "#5a3414");
                paintBlock(context, 11, 9, 1, 2, "#c98a1e");
                paintBlock(context, 9, 12, 5, 1, "#5a3414");
            }
        }
    }
}
