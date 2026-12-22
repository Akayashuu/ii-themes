import QtQuick
import qs.modules.common
import qs.modules.kit.core
import qs.services

Theme {
    card: "#060b07"
    accent: "#3ddc6a"
    text: "#d3f5da"

    Override {
        slot: "bar.clock"

        Item {
            implicitWidth: Style.vertical ? Appearance.sizes.verticalBarWidth : digits.implicitWidth
            implicitHeight: Style.vertical ? digits.implicitHeight : Appearance.sizes.barHeight

            Grid {
                id: digits
                anchors.centerIn: parent
                columns: Style.vertical ? 1 : 2
                spacing: Style.vertical ? 5 : 6

                Repeater {
                    model: DateTime.time.match(/\d+/g)
                    delegate: PixelSprite {
                        required property string modelData
                        required property int index
                        pixelSize: 3
                        frames: [PixelArt.compose(modelData.padStart(2, "0"))]
                        color: index === 0 ? Style.accent : Style.text
                    }
                }
            }
        }
    }

    scene: PixelScene {
        property real fallen: 40
        readonly property string alphabet: "01<>[]{}#$%&*+=/;:?ABCDEF"
        readonly property int cellWidth: 9
        readonly property int cellHeight: 11
        readonly property int lanes: Math.floor(width / cellWidth)
        readonly property int lines: Math.floor(height / cellHeight)
        readonly property int trail: 4 + Math.round(level * 6)

        function glyphAt(lane, line) {
            const change = Math.floor((time + lane * 5 + line * 11) / 14);
            return alphabet[Math.floor(scatter(lane * 31 + line * 7 + change) * alphabet.length)];
        }

        function paintGlyph(context, lane, line, ink) {
            context.fillStyle = ink;
            context.fillText(glyphAt(lane, line), lane * cellWidth, line * cellHeight + 10);
        }

        function paintRain(context) {
            for (let lane = 0; lane < lanes; lane++) {
                if (scatter(lane + 5) > 0.6 + level * 0.4)
                    continue;
                const loop = lines + trail + Math.floor(scatter(lane + 90) * 3);
                const head = Math.floor((fallen * (0.5 + scatter(lane + 40)) + scatter(lane) * loop) % loop);
                for (let step = 0; step < trail; step++) {
                    const line = head - step;
                    if (line >= 0 && line < lines)
                        paintGlyph(context, lane, line, step === 0 ? Style.text : blend(Style.card, tint, 1 - step / trail));
                }
            }
        }

        function paintStatic(context) {
            const message = "PAS DE SIGNAL";
            const start = Math.floor((lanes - message.length) / 2);
            const middle = Math.floor(lines / 2);
            for (let lane = 0; lane < lanes; lane++) {
                for (let line = 0; line < lines; line++) {
                    if (line !== middle && scatter(lane * 3 + line * 71 + Math.floor(time / 10)) < 0.3)
                        paintGlyph(context, lane, line, Style.track);
                }
            }
            if (time % 14 > 10)
                return;
            context.fillStyle = Style.text;
            [...message].forEach((letter, index) => context.fillText(letter, (start + index) * cellWidth, middle * cellHeight + 10));
        }

        onAdvanced: fallen += 0.18 + agitation * 1.1
        onDrawn: context => {
            context.font = `11px "${Style.family}"`;
            if (asleep)
                paintStatic(context);
            else
                paintRain(context);
        }
    }
}
