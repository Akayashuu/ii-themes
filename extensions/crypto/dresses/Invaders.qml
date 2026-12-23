import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                const phase = time % 60;
                const squeeze = phase < 12 ? Math.abs(Math.cos(phase / 12 * Math.PI)) : 1;
                const half = Math.max(1, Math.round(8 * squeeze));
                for (let y = -8; y <= 8; y++) {
                    const girth = Math.floor(Math.sqrt(70 - y * y) * half / 8);
                    for (let x = -girth; x <= girth; x++) {
                        const rim = Math.abs(x) >= girth - 1 || Math.abs(y) > 6;
                        paintPixels(context, centre + x, middle + y, 1, rim ? (x + y > 0 ? "#b8791a" : "#fff3b8") : "#ffd23c");
                    }
                }
                if (squeeze > 0.8)
                    engrave(context, "#7a4a00");
            }
        }
    }
}
