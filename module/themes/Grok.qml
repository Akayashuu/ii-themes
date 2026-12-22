import QtQuick
import qs.modules.kit.core

Theme {
    card: "#050505"
    accent: "#e8e8e8"
    text: "#f5f5f5"

    scene: PixelScene {
        property real turned: 0
        readonly property int horizon: 7

        function brightnessAt(x, y) {
            const distance = Math.hypot(x, y * 3.1);
            const reach = asleep ? 16 : 20 + level * 22;
            if (distance < 11 || distance > reach)
                return 0;
            const swirl = 0.5 + 0.5 * Math.sin(Math.atan2(y * 3.1, x) * 3 - turned + distance * 0.35);
            return (1 - (distance - 11) / (reach - 11)) * (0.55 + swirl * 0.75);
        }

        function paintDisk(context, front) {
            for (let y = front ? 0 : -13; y <= (front ? 13 : -1); y++) {
                for (let x = -44; x <= 44; x++) {
                    const strength = Math.floor(brightnessAt(x, y) * 4 + dither(x + 64, y + 32));
                    if (strength > 0)
                        paintPixels(context, 45 + x, 13 + y, 1, blend(Style.card, tint, Math.min(1, 0.12 + strength * 0.24)));
                }
            }
        }

        onAdvanced: turned += asleep ? 0.02 : 0.12 + agitation * 0.9
        onDrawn: context => {
            paintStars(context, 26, 11);
            paintDisk(context, false);
            paintDisc(context, 45, 13, horizon + 1, blend(Style.card, tint, 0.9));
            paintDisc(context, 45, 13, horizon, "#000000");
            paintDisk(context, true);
            if (asleep)
                paintSnore(context, 56, 5);
        }
    }
}
