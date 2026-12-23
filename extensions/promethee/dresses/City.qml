import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                const buzz = lit && (time % 41 === 3 || time % 41 === 5);
                const tubes = lit && !buzz ? ["#ff5fa2", "#5ee7ff"] : ["#5e3350", "#2f4f63"];
                stamp(context, [
                    ".......#.......",
                    ".......##......",
                    "......#..#.....",
                    ".....#...#.....",
                    "....#....#..#..",
                    "...#.....#.##..",
                    "...#......#..#.",
                    "..#.....o....#.",
                    "..#....oo.....#",
                    ".#....o..o....#",
                    ".#...o...o....#",
                    ".#...o....o...#",
                    "..#..o....o..#.",
                    "..##..o..o..##.",
                    "....##....##...",
                    "......####....."
                ], 3, 1, { "#": tubes[0], "o": tubes[1] });
            }
        }
    }
}
