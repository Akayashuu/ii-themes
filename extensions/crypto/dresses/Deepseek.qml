import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                const bob = Math.round(Math.sin(time * 0.14));
                disc(context, 8, (distance, angle, x, y) => distance > 7.4 ? "#9fb4ff" : distance > 5.6 && angle > -2.7 && angle < -1.9 ? "#ffffff" : distance > 6 ? "#3f5bd8" : "#2c45b8", centre, middle + bob);
                engrave(context, "#ffffff", centre, middle + bob);
            }
        }
    }
}
