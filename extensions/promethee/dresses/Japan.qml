import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                const sway = lit ? Math.round(Math.sin(time * 0.14)) : 0;
                paintBlock(context, 11, 0, 1, 2, "#3a2a2a");
                paintBlock(context, 8 + sway, 2, 7, 1, "#2a1d1d");
                for (let line = 0; line < 12; line++) {
                    const half = [5, 6, 7, 7, 8, 8, 8, 8, 7, 7, 6, 5][line];
                    const glowing = lit ? 1 - Math.abs(line - 6) / 14 : 0.45;
                    for (let x = -half; x <= half; x++)
                        paintPixels(context, centre + x + sway, 3 + line, 1, line % 3 === 2 ? "#8e1626" : lit && Math.abs(x) < 4 * glowing ? "#ff7a4f" : lit ? "#d8323f" : "#a8545c");
                }
                stamp(context, ["..#..", "#####", "..#..", ".#.#.", "#...#"], centre - 2 + sway, 6, { "#": lit ? "#fff0c8" : "#f1d8d0" });
                paintBlock(context, 8 + sway, 15, 7, 1, "#2a1d1d");
                paintBlock(context, 11 + sway, 16, 1, 2, "#d8a02c");
            }
        }
    }
}
