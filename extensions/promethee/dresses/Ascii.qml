import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                const bob = Math.round(Math.sin(time * 0.18));
                const lamp = lit && time % 23 !== 0;
                if (lamp)
                    disc(context, 5, distance => distance > 2 && (Math.round(distance) + time) % 3 === 0 ? over("#ffe27a", 0.45) : null, 16, 5 + bob);
                paintBlock(context, 9, 3 + bob, 5, 1, "#6fb7d6");
                paintBlock(context, 14, 4 + bob, 1, 1, "#6fb7d6");
                paintBlock(context, 15, 4 + bob, 3, 3, lamp ? "#fff3b0" : over(Style.text, 0.4));
                stamp(context, [
                    ".....####.....",
                    "#...#######...",
                    "##.#########..",
                    ".########ww##.",
                    ".########we###",
                    "..############",
                    ".#######t.t.t.",
                    "##.#####......",
                    "#...######t.t#",
                    "......#######."
                ], 2, 6 + bob, { "#": "#2f7fa8", "w": "#ffffff", "e": "#06131c", "t": "#ffffff" });
            }
        }
    }
}
