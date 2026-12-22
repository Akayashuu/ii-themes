import QtQuick
import qs.modules.kit.core

Theme {
    card: "#0a0f22"
    accent: "#6f8dff"
    text: "#f3f4fa"

    scene: PixelScene {
        readonly property int ground: rows - 2
        readonly property int towerHeight: 23
        readonly property int tower: 45
        readonly property var rockets: ["#4f74ff", "#ffffff", "#ff4658"]

        function paintTower(context) {
            for (let step = 0; step < towerHeight; step++) {
                const ascent = step / towerHeight;
                const half = 9 * Math.pow(1 - ascent, 2.3) + 0.4;
                const y = ground - 1 - step;
                const deck = step === 6 || step === 12;
                const lit = !asleep && ascent < level;
                const iron = lit ? (stormy ? tint : "#f2b84b") : blend(Style.card, Style.muted, 0.55);
                for (let x = -Math.round(half) - (deck ? 1 : 0); x <= Math.round(half) + (deck ? 1 : 0); x++) {
                    const legs = step < 5 && Math.abs(x) < 5.5 - step * 0.9;
                    const lattice = !deck && Math.abs(x) < half - 1.2 && (x + step) % 2 !== 0;
                    if (legs || lattice)
                        continue;
                    const sparkling = lit && Math.random() < 0.03 + agitation * 0.25;
                    paintPixels(context, tower + x, y, 1, sparkling ? "#fffbe0" : iron);
                }
            }
            if (!asleep)
                paintPixels(context, tower, ground - towerHeight - 1, 1, time % 10 < 5 ? "#ffffff" : tint);
        }

        function paintFlag(context) {
            paintBlock(context, 6, 6, 1, ground - 6, Style.muted);
            for (let x = 0; x < 18; x++) {
                const wave = asleep ? Math.round(x * 0.25) : Math.round(Math.sin(x * 0.4 - time * (0.2 + agitation * 0.4)) * (x / 13));
                paintBlock(context, 7 + x, 7 + wave, 1, 9, faded(["#2f55e8", "#f6f6f6", "#ef4135"][Math.floor(x / 6)]));
            }
        }

        function paintFireworks(context) {
            const cycle = 34 - Math.round(agitation * 16);
            for (let shell = 0; shell < 3; shell++) {
                const clock = time + shell * 13;
                const age = clock % cycle;
                const seed = Math.floor(clock / cycle) + shell * 40;
                const x = 62 + scatter(seed) * 22;
                const y = 5 + scatter(seed + 9) * 8;
                const ink = rockets[(seed + shell) % 3];
                if (age < 8) {
                    paintBlock(context, x, ground - (ground - y) * age / 8, 1, 2, "#ffe9a8");
                    continue;
                }
                const spread = (age - 8) * 0.6;
                const strength = Math.max(0, 1 - (age - 8) / 16);
                for (let ray = 0; ray < 12 && strength > 0; ray++) {
                    const angle = ray * Math.PI / 6;
                    for (let tail = 0; tail < 2; tail++) {
                        const distance = Math.max(0, Math.min(8, spread) - tail * 1.5);
                        paintBlock(context, x + Math.cos(angle) * distance, y + Math.sin(angle) * distance + age * 0.06, 1, 1, blend(Style.card, ink, strength * (1 - tail * 0.4)));
                    }
                }
            }
        }

        onDrawn: context => {
            paintStars(context, 12, 5, 12);
            if (!asleep)
                paintFireworks(context);
            paintBlock(context, 0, ground, columns, 2, Style.track);
            paintFlag(context);
            paintTower(context);
            if (asleep)
                paintSnore(context, 52, 6);
        }
    }
}
