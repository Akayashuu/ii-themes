import QtQuick
import qs.modules.kit.core

Theme {
    card: "#14161d"
    accent: "#f2a65a"
    text: "#f1ece4"

    skin: Skin {
        plate: "#d914161d"
        edge: "#4a3f3a"
        glow: "#f2a65a"
        words: ({
            promethee: Lang.tr("My focus"),
            crypto: Lang.tr("My price")
        })
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: world
            swing: 56

            PixelScene {
                anchors.fill: parent
                still: true
                vitals: world.vitals
                cue: world.outline
                onDrawn: context => {
                    paintStars(context, Math.round(columns / 5), 3, world.horizon / 3 - 10);
                    for (let x = 0; x < columns; x++) {
                        const top = Math.round(world.surfaceAt(x * 3) / 3);
                        paintBlock(context, x, top, 1, rows - top, blend(Style.card, tint, 0.22));
                        paintBlock(context, x, top, 1, 1, tint);
                    }
                }
            }

            PixelScene {
                id: comet
                x: world.snap(world.crossing(world.travel * 4, width))
                y: world.snap(world.surfaceAt(x + width)) - height - 12
                width: 60
                height: 9
                vitals: world.vitals
                onDrawn: context => {
                    for (let x = 0; x < columns; x++)
                        paintPixels(context, x, 1, 1, blend(Style.card, tint, x / columns));
                    paintBlock(context, columns - 3, 0, 3, 3, tint);
                }
            }
        }
    }
}
