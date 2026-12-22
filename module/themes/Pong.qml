import QtQuick
import qs.modules.kit.core

Theme {
    card: "#0a0a0a"
    accent: "#f0f0f0"
    text: "#f0f0f0"

    scene: PixelScene {
        property real played: 20
        readonly property int paddle: 7

        function ballAt(moment) {
            return Qt.point(5 + bounce(moment * 1.5, columns - 12), 1 + bounce(moment * 0.83, rows - 4));
        }

        function paintScore(context, ratio, x, ink) {
            const digits = PixelArt.compose(String(Math.round(ratio * 100)));
            paintSprite(context, digits, x - Math.floor(digits[0].length / 2), 2, { "#": ink }, ink);
        }

        function paintPaddle(context, x, near) {
            const ball = ballAt(played);
            const idle = rows / 2 + Math.sin(played * 0.08) * 6;
            const target = near ? ball.y : idle + (ball.y - idle) * 0.45;
            const y = asleep ? rows / 2 - 3 : Math.max(0, Math.min(rows - paddle, target - paddle / 2 + 1));
            paintBlock(context, x, y, 2, paddle, tint);
        }

        onAdvanced: played += asleep ? 0 : 0.6 + agitation * 2.4
        onDrawn: context => {
            for (let y = 0; y < rows; y += 4)
                paintBlock(context, 44, y, 2, 2, Style.track);
            if (!asleep) {
                paintScore(context, level, 28, blend(Style.card, Style.text, 0.45));
                paintScore(context, agitation, 62, blend(Style.card, Style.text, 0.45));
            }
            const ball = ballAt(played);
            paintPaddle(context, 2, ball.x < columns * 0.4);
            paintPaddle(context, columns - 4, ball.x > columns * 0.6);
            if (asleep) {
                paintSnore(context, 48, 10);
                return;
            }
            for (let trail = 3; trail >= 0; trail--) {
                const past = ballAt(played - trail * 1.2);
                paintBlock(context, past.x, past.y, 2, 2, blend(Style.card, tint, 1 - trail * 0.25));
            }
        }
    }
}
