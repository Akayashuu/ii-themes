import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                const steps = [4, 4, 4, 7, 7, 7, 9, 9, 9, 9, 9, 7, 7, 7, 4, 4, 4];
                steps.forEach((half, line) => {
                    for (let x = -half; x <= half; x++) {
                        const rim = Math.abs(x) === half || line === 0 || line === 16 || Math.abs(x) > (steps[line - 1] ?? 0) || Math.abs(x) > (steps[line + 1] ?? 0);
                        const gleam = wrap(x + line - time * 0.8, 60) < 3;
                        paintPixels(context, centre + x, 1 + line, 1, rim ? "#b9722a" : gleam ? "#fff3c0" : "#ffcf5a");
                    }
                });
                engrave(context, "#7a2f1a");
            }
        }
    }
}
