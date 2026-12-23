import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                disc(context, 9, (distance, angle) => distance > 8 ? (Math.floor((angle + 4) * 5 + Math.sin(time * 0.1)) % 2 ? "#c92f25" : "#ef4135") : distance > 7 ? "#ef4135" : distance > 5.9 ? "#ffffff" : "#2348d6");
                engrave(context, "#ffffff");
            }
        }
    }
}
