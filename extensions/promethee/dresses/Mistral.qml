import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                const letter = ["##...##", "###.###", "#######", "##.#.##", "##...##"];
                letter.forEach((row, line) => {
                    for (let column = 0; column < 7; column++) {
                        if (row[column] === "#")
                            paintBlock(context, column * 3, 1 + line * 3, 3, 3, Style.theme.stripes[lit ? wrap(line - Math.floor(time / 6), 5) : line]);
                    }
                });
            }
        }
    }
}
