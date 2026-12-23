import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                const nod = time % 50 < 4 ? 1 : 0;
                stamp(context, [
                    ".#.........#.",
                    "###.......###",
                    "#p##.....##p#",
                    "#pp##...##pp#",
                    "#ppp#####ppp#",
                    "#############"
                ], 5, nod, { "#": "#e07a16", "p": "#ffb3c7" });
                disc(context, 7, (distance, angle, x, y) => distance > 6.4 ? "#e07a16" : x + y < -6 ? "#ffe9a8" : "#ffc247", centre, 10);
                engrave(context, "#7a3a00", centre, 10);
            }
        }
    }
}
