import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                const track = [];
                for (let step = 0; step < 5; step++)
                    track.push([step, 0]);
                for (let step = 0; step < 5; step++)
                    track.push([5, step]);
                for (let step = 5; step > 0; step--)
                    track.push([step, 5]);
                for (let step = 5; step > 0; step--)
                    track.push([0, step]);
                const head = lit ? Math.floor(time / 2) : 3;
                for (let step = 12; step >= 0; step--) {
                    const [x, y] = track[wrap(head - step, track.length)];
                    paintBlock(context, 2 + x * 3, y * 3, 3, 3, over("#1d2a10", step % 2 ? 0.78 : 1));
                }
                const [headX, headY] = track[wrap(head, track.length)];
                paintBlock(context, 3 + headX * 3, 1 + headY * 3, 1, 1, "#d3e88a");
                if (!lit || time % 8 < 6)
                    stamp(context, ["..g.", ".##.", "####", "####", ".##."], 9, 6, { "#": "#9c1f1a", "g": "#1d2a10" });
            }
        }
    }
}
