import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                const shake = lit && time % 4 < 2 ? 1 : 0;
                stamp(context, [
                    "....r....",
                    "...rrr...",
                    "...###...",
                    "..#####..",
                    "..#bbb#..",
                    "..#bbb#..",
                    "..#####..",
                    "..#####..",
                    ".r#####r.",
                    "rr#####rr",
                    "r..###..r"
                ], 7, lit ? shake : 5, { "#": "#e6ecff", "r": "#ff5f6d", "b": lit ? "#6fe3ff" : "#4a5a7a" });
                if (lit) {
                    const burn = 4 + time % 3;
                    for (let line = 0; line < burn; line++) {
                        const half = line < 2 ? 1 : 0;
                        paintBlock(context, 11 - half, 11 + shake + line, half * 2 + 1, 1, line < 2 ? "#fff3b0" : line < 4 ? "#ffb347" : "#ff5f3c");
                    }
                    for (let index = 0; index < 6; index++)
                        paintBlock(context, scatter(index) * 22, wrap(time * (0.7 + scatter(index + 4)) + index * 7, 20), 1, 2, over("#ffffff", 0.5));
                } else {
                    paintBlock(context, 4, 16, 15, 1, "#7b84a8");
                }
            }
        }
    }
}
