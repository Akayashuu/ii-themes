import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                const swing = Math.round(Math.sin(time * 0.12) * 1.4);
                paintBlock(context, centre + Math.round(swing / 2), 0, 1, 1, "#ffd75e");
                paintBlock(context, centre - 2 + swing, 1, 5, 2, "#ffd75e");
                disc(context, 7, (distance, angle, x, y) => distance > 6.4 ? "#94202b" : distance > 4.6 && angle > -2.7 && angle < -1.9 ? "#ffb9bd" : "#e23b46", centre + swing, 10);
                engrave(context, "#fff6dc", centre + swing, 10);
            }
        }
    }
}
