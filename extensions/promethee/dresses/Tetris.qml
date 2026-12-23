import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                const shapes = [
                    ["###", ".#."],
                    [".#", "##", ".#"],
                    [".#.", "###"],
                    ["#.", "##", "#."]
                ];
                const turned = lit ? Math.floor(time / 7) : 0;
                const shape = shapes[turned % 4];
                const ink = lit ? Style.theme.inks[Math.floor(turned / 4) % Style.theme.inks.length] : "#7a7492";
                const offsetX = Math.round(centre - shape[0].length * 2.5);
                const offsetY = Math.round(middle - shape.length * 2.5);
                shape.forEach((row, line) => {
                    for (let column = 0; column < row.length; column++) {
                        if (row[column] !== "#")
                            continue;
                        const x = offsetX + column * 5;
                        const y = offsetY + line * 5;
                        paintBlock(context, x, y, 5, 5, blend(ink, "#000000", 0.4));
                        paintBlock(context, x, y, 4, 4, blend(ink, "#ffffff", 0.45));
                        paintBlock(context, x + 1, y + 1, 3, 3, ink);
                    }
                });
            }
        }
    }
}
