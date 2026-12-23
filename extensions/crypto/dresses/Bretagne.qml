import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                const tilt = Math.sin(time * 0.12) * 0.3;
                disc(context, 8, (distance, angle) => distance > 5.6 ? (Math.floor((angle + tilt + Math.PI) / (Math.PI / 4)) % 2 ? "#e0424c" : distance > 7.6 ? "#c9d5d6" : "#ffffff") : "#12323a");
                engrave(context, "#ffffff");
            }
        }
    }
}
