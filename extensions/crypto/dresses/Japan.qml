import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                disc(context, 9, (distance, angle) => {
                    const lobe = Math.abs(Math.cos(2.5 * (angle + Math.PI / 2 + Math.sin(time * 0.08) * 0.12)));
                    const reach = 5.6 + 3.6 * Math.pow(lobe, 0.7);
                    return distance > reach ? null : distance > reach - 1 ? "#f07ba0" : distance > 6 ? "#ffb3ca" : "#ffd9e4";
                });
                engrave(context, "#a01c3a");
            }
        }
    }
}
