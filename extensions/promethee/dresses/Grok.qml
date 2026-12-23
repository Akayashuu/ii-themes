import QtQuick
import qs.modules.kit.core

Dress {
    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                const spin = time * 0.22;
                const strength = lit ? 1 : 0.9;
                const disk = front => {
                    for (const [reach, dim] of [[11, 0.45], [10, 0.8], [9, 1], [8, 0.9]]) {
                        for (let step = 0; step < 72; step++) {
                            const angle = step / 72 * Math.PI * 2;
                            if (Math.sin(angle) >= 0 !== front)
                                continue;
                            const heat = 0.5 + 0.5 * Math.cos(angle * 2 - spin * 2 + reach * 0.7);
                            const ink = over("#ffffff", strength * dim * (0.35 + heat * 0.65));
                            paintPixels(context, centre + Math.round(reach * Math.cos(angle)), middle + Math.round(reach * 0.24 * Math.sin(angle) - Math.cos(angle) * 2), 1, ink);
                        }
                    }
                };
                disk(false);
                disc(context, 7, (distance, angle, x, y) => {
                    const beam = 0.5 + 0.5 * Math.cos(angle * 2 + spin);
                    if (distance > 6.4)
                        return over("#ffffff", strength * (0.45 + beam * 0.55));
                    if (distance > 5.4)
                        return over("#ffffff", strength * (0.2 + (y < 0 ? 0.35 : 0.1) * beam));
                    return "#000000";
                });
                disk(true);
                if (lit) {
                    for (let index = 0; index < 5; index++) {
                        const fall = wrap(time * 0.035 + index / 5, 1);
                        const angle = index * 2.4 + fall * 4;
                        paintPixels(context, centre + Math.round((11 - fall * 4) * Math.cos(angle)), middle + Math.round((9 - fall * 2) * Math.sin(angle)), 1, over("#ffffff", 0.4 + fall * 0.6));
                    }
                }
            }
        }
    }
}
