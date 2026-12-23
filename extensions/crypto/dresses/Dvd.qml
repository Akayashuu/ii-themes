import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                disc(context, 9, (distance, angle) => {
                    if (distance > 8.4)
                        return "#8f8a99";
                    const sweep = wrap(angle + time * 0.12, Math.PI) / Math.PI * Style.theme.neons.length;
                    const gleam = over(Style.theme.neons[Math.floor(sweep)], 0.8);
                    return distance > 6 ? gleam : "#1c1822";
                });
                engrave(context, "#ffffff");
            }
        }
    }
}
