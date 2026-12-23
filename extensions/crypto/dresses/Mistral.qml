import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                for (let line = 0; line < 17; line++) {
                    const inset = line === 0 || line === 16 ? 2 : line === 1 || line === 15 ? 1 : 0;
                    for (let x = inset; x < 19 - inset; x++)
                        paintPixels(context, 2 + x, 1 + line, 1, Style.theme.stripes[Math.min(4, Math.floor(line / 3.4 + (dither(x, line) - 0.5) * 0.7 + 0.2 * Math.sin(x * 0.5 + time * 0.2)))] ?? Style.theme.stripes[0]);
                }
                engrave(context, "#1a0c04");
            }
        }
    }
}
