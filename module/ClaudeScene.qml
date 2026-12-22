import QtQuick

PixelScene {
    id: root
    property real walked: 12
    property real turned: 0
    readonly property int floor: rows - 3

    function paintSpark(context) {
        const centreX = 70;
        const centreY = 11;
        for (let ray = 0; ray < 11; ray++) {
            const angle = turned + ray * Math.PI * 2 / 11;
            const pulse = 1 + 0.18 * Math.sin(time * 0.25 + ray * 2.1);
            const reach = asleep ? 3 : (4 + level * 7) * pulse;
            for (let distance = 0; distance < reach; distance += 0.5)
                paintBlock(context, centreX + Math.cos(angle) * distance, centreY + Math.sin(angle) * distance, distance < reach * 0.6 ? 2 : 1, 1, tint);
        }
    }

    function paintThoughts(context) {
        for (let index = 0; index < 14; index++) {
            const rise = wrap(scatter(index) * floor + time * (0.05 + agitation * 0.3), floor);
            const ink = blend(MachineSettings.card, tint, 0.2 + 0.4 * scatter(index + 9));
            paintPixels(context, Math.floor(scatter(index + 20) * columns), Math.floor(floor - rise), 1 + index % 3, ink);
        }
    }

    function paintCritter(context) {
        const lane = 42;
        const x = asleep ? 18 : 3 + Math.floor(bounce(walked, lane));
        const critter = PixelArt.critter[asleep ? 2 : Math.floor(walked / 2) % 2];
        const hop = awake && time % 60 < 8 ? Math.round(Math.sin(time % 60 / 8 * Math.PI) * 4) : 0;
        paintSprite(context, critter, x, floor - critter.length - hop, { "#": faded("#d97757"), "e": "#1f1e1b" }, faded("#e89a7e"));
        if (asleep)
            paintSnore(context, x + 16, floor - 9);
    }

    onAdvanced: {
        walked += 0.25 + agitation * 1.6;
        turned += asleep ? 0 : 0.02 + agitation * 0.2;
    }
    onDrawn: context => {
        paintThoughts(context);
        paintSpark(context);
        paintBlock(context, 0, floor, columns, 1, MachineSettings.muted);
        paintCritter(context);
    }
}
