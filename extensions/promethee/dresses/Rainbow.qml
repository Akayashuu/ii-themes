import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                const wave = lit ? Math.floor(time / 3) : 0;
                for (let radius = 10; radius > 4; radius--) {
                    for (let x = -radius; x <= radius; x++) {
                        const tall = Math.round(Math.sqrt(radius * radius + 2 - x * x));
                        paintBlock(context, centre + x, 13 - tall, 1, tall, lit ? Style.theme.bands[wrap(10 - radius + wave, 6)] : over(Style.theme.bands[10 - radius], 0.55));
                    }
                }
                for (let x = -4; x <= 4; x++)
                    paintBlock(context, centre + x, 13 - Math.round(Math.sqrt(18 - x * x)), 1, Math.round(Math.sqrt(18 - x * x)), ground);
                for (const x of [0, 14]) {
                    paintBlock(context, x + 2, 12, 5, 1, "#ffffff");
                    paintBlock(context, x + 1, 13, 7, 3, "#ffffff");
                    paintBlock(context, x + 2, 16, 5, 1, "#e6d6f2");
                }
                if (lit)
                    stamp(context, ["..#..", ".###.", "#####", ".###.", ".#.#."], centre - 2, 8 + (time % 10 < 5 ? 0 : 1), { "#": "#ffe14f" });
            }
        }
    }
}
