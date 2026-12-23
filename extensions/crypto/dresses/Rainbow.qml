import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                disc(context, 9, (distance, angle) => distance > 7.9 ? "#c98a4b" : distance > 5.9 ? Style.theme.bands[Math.floor(wrap(angle + time * 0.1, Math.PI * 2) / (Math.PI * 2) * 6)] : "#ffd3ec");
                engrave(context, "#8a2f7a");
            }
        }
    }
}
