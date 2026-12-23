import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                const frame = Style.theme.invaderFrames[lit ? Math.floor(time / 4) % 2 : 0];
                const hop = lit && time % 16 < 8 ? 1 : 0;
                frame.forEach((row, line) => {
                    for (let column = 0; column < row.length; column++) {
                        if (row[column] !== ".")
                            paintBlock(context, 3 + column * 2, 1 + line * 2 + hop, 2, 2, row[column] === "e" ? (lit ? "#ff4f6a" : ground) : lit ? "#6dff8a" : "#5f8068");
                    }
                });
                if (lit && time % 12 < 7)
                    paintBlock(context, 11, 14 + time % 12 % 4, 1, 2, "#ffffff");
            }
        }
    }
}
