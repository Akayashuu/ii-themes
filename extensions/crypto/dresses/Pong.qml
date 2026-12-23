import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                const flash = time % 40 < 3;
                const face = flash ? "#000000" : "#ffffff";
                paintBlock(context, 3, 1, 17, 17, "#ffffff");
                paintBlock(context, 4, 2, 15, 15, face);
                engrave(context, flash ? "#ffffff" : "#000000");
            }
        }
    }
}
