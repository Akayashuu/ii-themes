import QtQuick
import qs.modules.kit.core

Theme {
    card: "#0d1208"
    accent: "#a4d13f"
    text: "#e9f2d8"

    scene: PixelScene {
        property real crawled: 150
        readonly property int across: Math.floor(columns / 3)
        readonly property int down: 8
        readonly property int circuit: across * down
        readonly property int bodyLength: asleep ? 12 : 8 + Math.round(level * 110)

        function cellAt(position) {
            const place = wrap(position, circuit);
            const lap = across - 1;
            if (place >= lap * down)
                return Qt.point(0, down - 1 - (place - lap * down));
            const row = Math.floor(place / lap);
            const step = place % lap;
            return Qt.point(row % 2 ? lap - step : 1 + step, row);
        }

        function paintBody(context) {
            const head = Math.floor(crawled);
            for (let segment = bodyLength; segment >= 0; segment--) {
                const cell = cellAt(head - segment);
                const next = cellAt(head - segment + 1);
                const ink = segment === 0 ? Style.text : blend(Style.card, tint, 1 - segment / bodyLength * 0.65);
                const left = segment ? Math.min(cell.x, next.x) : cell.x;
                const top = segment ? Math.min(cell.y, next.y) : cell.y;
                const wide = segment && cell.x !== next.x ? 5 : 2;
                const tall = segment && cell.y !== next.y ? 5 : 2;
                paintBlock(context, left * 3, top * 3 + 1, wide, tall, ink);
            }
        }

        function paintApple(context) {
            const meal = Math.ceil(Math.floor(crawled + 1) / 37) * 37;
            const cell = cellAt(meal);
            paintBlock(context, cell.x * 3, cell.y * 3 + 1, 2, 2, time % 8 < 6 ? "#ff5f6d" : "#ffd0d4");
        }

        onAdvanced: crawled += asleep ? 0 : 0.3 + agitation * 2
        onDrawn: context => {
            for (let x = 0; x < across; x++) {
                for (let y = 0; y < down; y++)
                    paintPixels(context, x * 3, y * 3 + 1, 1, Style.track);
            }
            paintBody(context);
            if (asleep)
                paintSnore(context, 44, 12);
            else
                paintApple(context);
        }
    }
}
