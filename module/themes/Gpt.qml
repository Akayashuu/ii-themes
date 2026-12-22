import QtQuick
import qs.modules.kit.core

Theme {
    card: "#0d0d0d"
    accent: "#19c37d"
    text: "#ececec"

    scene: PixelScene {
        property real typed: 60
        property real turned: 0
        readonly property int lineCount: 2 + Math.round(level * 4)
        readonly property int lineWidth: 50

        function paintBlossom(context) {
            const centreX = 73;
            const centreY = 12;
            for (let y = -11; y <= 11; y++) {
                for (let x = -11; x <= 11; x++) {
                    const distance = Math.hypot(x, y);
                    const angle = Math.atan2(y, x) + turned;
                    const outer = 7.2 + 3.2 * Math.abs(Math.cos(angle * 3));
                    const inner = 3.4 + 1.4 * Math.cos(angle * 6);
                    const spoke = distance > inner && distance < outer && Math.abs(Math.sin(angle * 3 + distance * 0.22)) < 0.2;
                    if (Math.abs(distance - outer) < 0.8 || Math.abs(distance - inner) < 0.6 || spoke)
                        paintPixels(context, centreX + x, centreY + y, 1, Math.abs(distance - outer) < 0.8 ? tint : blend(Style.card, tint, 0.6));
                }
            }
        }

        function paintAnswer(context) {
            const total = lineCount * lineWidth;
            const shown = asleep ? 0 : typed % (total + 30);
            for (let line = 0; line < lineCount; line++) {
                const y = 2 + line * 4;
                let x = 0;
                for (let word = 0; x < lineWidth; word++) {
                    const length = 2 + Math.floor(scatter(line * 17 + word + Math.floor(typed / (total + 30)) * 5) * 7);
                    const visible = Math.min(length, lineWidth - x, shown - line * lineWidth - x);
                    if (visible > 0)
                        paintBlock(context, 3 + x, y, visible, 2, word % 5 === 2 ? tint : Style.muted);
                    x += length + 2;
                }
            }
            const cursor = Math.min(shown, total - 1);
            if (time % 10 < 6)
                paintBlock(context, 3 + cursor % lineWidth, 1 + Math.floor(cursor / lineWidth) * 4, 2, 3, Style.text);
        }

        onAdvanced: {
            typed += asleep ? 0 : 0.8 + agitation * 5;
            turned += asleep ? 0 : 0.015 + agitation * 0.12;
        }
        onDrawn: context => {
            paintAnswer(context);
            paintBlossom(context);
            if (asleep)
                paintSnore(context, 82, 5);
        }
    }
}
