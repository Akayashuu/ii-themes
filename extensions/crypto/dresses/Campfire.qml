import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                disc(context, 8, (distance, angle) => distance > 7 ? "#5a3720" : distance > 6 ? "#7b4d2b" : Math.round(distance + Math.sin(angle * 3) * 0.4) % 2 ? "#e8b67a" : "#f3cb93");
                engrave(context, "#4a2a14");
            }
        }
    }
}
