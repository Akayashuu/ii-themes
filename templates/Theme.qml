import QtQuick
import qs.modules.kit.core

Theme {
    card: "#14161d"
    accent: "#f2a65a"
    text: "#f1ece4"

    scene: PixelScene {
        readonly property int floor: rows - 3

        onDrawn: context => {
            for (let index = 0; index < 4 + level * 20; index++) {
                const x = wrap(scatter(index) * columns + time * (0.1 + agitation), columns);
                paintPixels(context, Math.floor(x), Math.floor(scatter(index + 40) * floor), 1, tint);
            }
            paintBlock(context, 0, floor, columns, 1, Style.muted);
        }
    }
}
