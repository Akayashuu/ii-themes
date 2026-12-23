import QtQuick
import qs.modules.kit.core
import qs.services
import "chatto.js" as Chatto

Item {
    id: root
    clip: true
    required property var vitals
    property var world: null
    property int pixelSize: 2
    property real girth: 78
    property int time: 0
    readonly property string module: world?.module ?? ""
    readonly property int columns: Math.ceil(width / pixelSize)
    readonly property int rows: Math.floor(height / pixelSize)
    readonly property real beat: time * 0.09
    readonly property int hour: DateTime.clock.hours
    readonly property bool night: hour >= 21 || hour < 7 || vitals.asleep && (module === "" || module === "machines")
    readonly property bool stormy: vitals.stormy
    readonly property real unit: world ? 1 : Math.max(1, Math.min(columns, rows)) / 180
    readonly property real half: columns / unit / 2
    readonly property bool wide: half > 120
    readonly property var ramp: night
        ? { sky: ["#0d1440", "#1d2766", "#3a3f8f", "#6d5bab", "#b07fb8"], far: ["#3d5b8c", "#34507d", "#2a426b"], turf: ["#5da36b", "#3d8159", "#2c684f", "#1f5145", "#163c39"], cloud: ["#8f8fd0", "#6d6fb8", "#5558a0", "#43468a"] }
        : stormy
        ? { sky: ["#c74a5e", "#e8706a", "#f79a7c", "#ffc79a", "#ffe9c4"], far: ["#c9c08a", "#b1ad7c", "#979a70"], turf: ["#dfdc6a", "#a9c04c", "#7da542", "#5b8a3c", "#406c36"], cloud: ["#fff3e6", "#ffd9c7", "#f3b3ac", "#d98f98"] }
        : { sky: ["#3f9df5", "#69b8fb", "#9bd2ff", "#cfe9ff", "#fff0d8"], far: ["#bfe6b0", "#a3d9a2", "#86c796"], turf: ["#d3f06e", "#9bdb4a", "#6dc13f", "#46a03a", "#2c7d38"], cloud: ["#ffffff", "#f1f4ff", "#d5e2fb", "#b5caf2"] }

    readonly property var crowd: [
        { x: 90, breadth: 9, coat: "purple" }, { x: 103, breadth: 10, coat: "yellow" }, { x: 76, breadth: 10, coat: "white" },
        { x: 62, breadth: 12, coat: "orange" }, { x: 117, breadth: 12, coat: "green" },
        { x: 47, breadth: 15, coat: "blue", mood: "curious" }, { x: 133, breadth: 15, coat: "pink" },
        { x: 13, breadth: 20, coat: "yellow", wear: "shades" }, { x: 30, breadth: 18, coat: "pink", wear: "beret" },
        { x: 151, breadth: 18, coat: "orange", mood: "curious" }, { x: 168, breadth: 21, coat: "blue", wear: "straw" }
    ].concat(wide ? [
        { x: 5, breadth: 25, coat: "white", mood: "curious" }, { x: 38, breadth: 15, coat: "green" },
        { x: 143, breadth: 16, coat: "purple" }, { x: 178, breadth: 24, coat: "green", wear: "beanie" }
    ] : [])
    readonly property var band: [
        { x: 32, base: 158, breadth: 40, coat: "purple", wear: "shades", phase: 0.24 },
        { x: 149, base: 159, breadth: 42, coat: "pink", wear: "beanie", phase: 0.24 },
        { x: 13, base: 175, breadth: 27, coat: "green", mood: "curious", phase: 0.8 },
        { x: 168, base: 176, breadth: 26, coat: "yellow", phase: 0.15 }
    ].concat(wide ? [
        { x: -18, base: 160, breadth: 38, coat: "white", mood: "curious", wear: "glasses", phase: 0.55 },
        { x: 203, base: 162, breadth: 40, coat: "blue", wear: "straw", phase: 0.95 },
        { x: -52, base: 174, breadth: 34, coat: "pink", wear: "beret", phase: 0.1 },
        { x: 234, base: 175, breadth: 32, coat: "orange", mood: "curious", phase: 0.45 }
    ] : [])

    readonly property var flanks: [
        { coat: "purple", wear: "shades", phase: 0.24 }, { coat: "pink", wear: "beanie", phase: 0.61 },
        { coat: "white", wear: "glasses", mood: "curious", phase: 0.55 }, { coat: "blue", wear: "straw", phase: 0.95 },
        { coat: "green", wear: "beret", phase: 0.1 }, { coat: "yellow", mood: "curious", phase: 0.4 }
    ]
    readonly property var fronts: [
        { coat: "green", mood: "curious", phase: 0.8 }, { coat: "yellow", phase: 0.15 },
        { coat: "pink", mood: "curious", phase: 0.35 }, { coat: "purple", phase: 0.6 }
    ]
    readonly property var climbers: [
        { place: 0.05, breadth: 16, coat: "blue", wear: "straw" }, { place: 0.2, breadth: 13, coat: "yellow" },
        { place: 0.32, breadth: 15, coat: "white", mood: "curious" }, { place: 0.45, breadth: 14, coat: "pink" },
        { place: 0.57, breadth: 19, coat: "orange" }, { place: 0.7, breadth: 14, coat: "green", mood: "curious" },
        { place: 0.81, breadth: 16, coat: "purple" }, { place: 0.93, breadth: 15, coat: "yellow", wear: "beanie" }
    ]
    readonly property var peekers: module === "crypto" ? [
        { place: 0.13, breadth: 32, coat: "purple", wear: "shades", phase: 0.24 },
        { place: 0.5, breadth: 38, coat: "orange", phase: 0.74 },
        { place: 0.86, breadth: 32, coat: "pink", wear: "beanie", phase: 0.5 }
    ] : [
        { place: 0.12, breadth: 32, coat: "purple", wear: "shades", phase: 0.24 },
        { place: 0.35, breadth: 26, coat: "green", mood: "curious", phase: 0.9 },
        { place: 0.63, breadth: 48, coat: "orange", phase: 0.74 },
        { place: 0.89, breadth: 32, coat: "pink", wear: "beanie", phase: 0.5 }
    ]
    readonly property string outline: world?.outline ?? `${width}:${height}`
    readonly property var cast: {
        outline;
        return !world ? parade() : module === "machines" ? village() : audience();
    }

    function across(x) {
        return columns / 2 + (x - 90) * unit;
    }

    function ridge(x) {
        const ripple = 1.5 * Math.sin(x / unit * 0.13);
        if (world)
            return world.surfaceAt(x * pixelSize) / pixelSize + ripple;
        const slope = Math.abs(x - columns / 2) / unit / half;
        return (119 - 38 * Math.pow(slope, 1.55) + ripple) * unit;
    }

    function perched(member, x) {
        return Object.assign({}, member, { x, base: ridge(x) + member.breadth * 0.42 * unit, breadth: member.breadth * unit, spring: 0.32 });
    }

    function parade() {
        const placed = band.map(member => Object.assign({}, member, { x: across(member.x), base: member.base * unit, breadth: member.breadth * unit, spring: 0.32 }));
        return [
            ...crowd.filter(member => member.breadth * unit > 6).map(member => perched(member, member.x / 180 * columns)),
            ...placed.filter(member => member.base < 170 * unit),
            { x: across(90), base: 168 * unit, breadth: girth * unit, coat: "orange", phase: 0.74, spring: 0.17 },
            ...placed.filter(member => member.base >= 170 * unit)
        ];
    }

    function village() {
        const stride = columns / world.stations;
        const sides = Array.from({ length: world.stations * 2 }, (unused, index) => index);
        const seated = (member, x, base, breadth) => Object.assign({ spring: 0.32 }, member, { x, base, breadth });
        return [
            ...sides.map(side => perched(climbers[side % climbers.length], (Math.floor(side / 2) + 0.5) * stride + (side % 2 ? 53 : -54))),
            ...sides.map(side => seated(flanks[side % flanks.length], (Math.floor(side / 2) + 0.5) * stride + (side % 2 ? 58 : -58), 159, 41)),
            ...world.relief.map((level, index) => ({ x: (index + 0.5) * stride, base: 168, breadth: Chatto.girthOf(level), coat: "orange", phase: 0.74 + index * 0.37, spring: 0.17, mood: world.sleepers[index] ? "asleep" : "happy" })),
            ...Array.from({ length: world.stations + 1 }, (unused, index) => seated(fronts[index % fronts.length], Math.max(13, Math.min(columns - 13, index * stride)), 176, 27))
        ];
    }

    function audience() {
        const base = (Style.skin.clearing + (module === "crypto" ? 22 : 8)) / pixelSize;
        return [
            ...climbers.filter((unused, index) => module === "crypto" || index % 3 === 1).map(member => perched(member, member.place * columns)),
            ...peekers.map(member => Object.assign({ base, spring: 0.24 }, member, { x: member.place * columns }))
        ];
    }

    function leap(phase, height, resting) {
        if (resting)
            return { lift: 0, stretch: 1 + 0.02 * Math.sin(beat * Math.PI * 2 / 3 + phase * 6) };
        const turn = wrap(beat / 2 + phase, 1);
        if (turn < 0.09)
            return { lift: 0, stretch: 1 - 0.13 * Math.sin(turn / 0.09 * Math.PI) };
        if (turn < 0.39) {
            const flight = (turn - 0.09) / 0.3;
            return { lift: height * 4 * flight * (1 - flight), stretch: 1 + 0.08 * Math.abs(1 - 2 * flight) };
        }
        if (turn < 0.5)
            return { lift: 0, stretch: 1 - 0.15 * Math.sin((turn - 0.39) / 0.11 * Math.PI) };
        return { lift: 0, stretch: 1 + 0.018 * Math.sin((turn - 0.5) * Math.PI * 4) };
    }

    function wrap(value, span) {
        return ((value % span) + span) % span;
    }

    Beat {
        running: root.visible
        interval: 90
        onTriggered: root.time++
    }

    function grade(inks, share, x, y) {
        const exact = Math.max(0, Math.min(0.999, share)) * (inks.length - 1);
        return inks[Math.floor(exact) + (exact % 1 > Chatto.dither(x, y) ? 1 : 0)];
    }

    function alongColumns(valueAt) {
        return Array.from({ length: columns + 1 }, (unused, x) => valueAt(x));
    }

    function paintGraded(fill, columns, from, to, inkAt) {
        Chatto.stamp(fill, 0, from, columns, to - from, (u, v, x, y) => inkAt(x, y));
    }

    function paintCloud(fill, x, y, size, seed) {
        const puffs = [[-0.95, 0.12, 0.42], [-0.45, -0.16, 0.6], [0.12, -0.34, 0.72], [0.62, -0.04, 0.55], [1.05, 0.16, 0.36]].map(([dx, dy, radius], index) => [x + dx * size, y + dy * size, radius * size * (0.9 + 0.2 * Chatto.scatter(seed + index))]);
        const inks = ramp.cloud;
        Chatto.stamp(fill, x - size * 1.6, y - size * 1.2, size * 3.2, size * 1.55, (u, v, px, py) => {
            let light = -1;
            for (let index = 0; index < puffs.length; index++) {
                const puff = puffs[index];
                const across = (px + 0.5 - puff[0]) / puff[2], down = (py + 0.5 - puff[1]) / puff[2];
                const reach = across * across + down * down;
                if (reach < 1)
                    light = Math.max(light, Math.sqrt(1 - reach) * 0.45 - down * 0.5 - across * 0.18 + 0.32);
            }
            return light < 0 && light !== -1 ? inks[3] : light === -1 ? null : grade(inks, 1 - light, px, py);
        });
    }

    function paintDaisy(fill, x, y, size) {
        if (size < 2) {
            fill(x, y, 2, 1, "#ffffff");
            return;
        }
        fill(x, y - size, 1, size, "#ffffff");
        fill(x, y + 1, 1, size, night ? "#b9c3ee" : "#dfe6f5");
        fill(x - size, y, size, 1, "#ffffff");
        fill(x + 1, y, size, 1, "#ffffff");
        if (size > 2)
            for (const [dx, dy] of [[-1, -1], [1, -1], [-1, 1], [1, 1]])
                fill(x + dx, y + dy, 1, 1, "#ffffff");
        fill(x, y, 1, 1, "#ffb81f");
    }

    function paintTuft(fill, x, y, tall, sway, ink) {
        for (let step = 0; step < tall; step++) {
            const lean = Math.round(sway * step / tall);
            fill(x + lean, y - step, 1, 1, ink);
            if (step < tall - 1)
                fill(x - 1 - Math.round(step * 0.5) + lean, y - step, 1, 1, ink);
            if (step < tall - 2)
                fill(x + 1 + Math.round(step * 0.5) + lean, y - step, 1, 1, ink);
        }
    }

    Canvas {
        anchors.fill: parent
        antialiasing: false
        readonly property var look: [root.ramp, root.outline, width, height]
        onLookChanged: requestPaint()
        onPaint: {
            const context = getContext("2d");
            context.reset();
            const fill = Chatto.brush(context, root.pixelSize);
            const { columns, rows } = root;
            const shore = root.world ? root.world.horizon / root.pixelSize - 6 : 104;
            const summit = root.world ? 40 : 74;
            const k = root.unit;
            const { sky, far, turf } = root.ramp;
            const heights = Array.from({ length: Math.ceil(122 * k) + 1 }, (unused, y) => Math.pow(y / (112 * k), 1.15));
            const hills = root.alongColumns(x => (shore - 7 * Math.sin(x / k * 0.045 + 1) - 3 * Math.sin(x / k * 0.12)) * k);
            const crests = root.alongColumns(x => root.ridge(x));
            const fringes = root.alongColumns(x => crests[x] - Chatto.scatter(x) * 1.6);
            root.paintGraded(fill, columns, 0, 122 * k, (x, y) => root.grade(sky, heights[y], x, y));
            if (root.night)
                for (let index = 0; index < 60; index++)
                    fill(Chatto.scatter(index) * columns, Chatto.scatter(index + 90) * 80 * k, 1, 1, index % 4 ? "#aeb4ee" : "#ffffff");
            root.paintGraded(fill, columns, (shore - 20) * k, (shore + 20) * k, (x, y) => y < hills[x] ? null : root.grade(far, (y - hills[x]) / (22 * k), x, y));
            root.paintGraded(fill, columns, summit * k, rows, (x, y) => {
                if (y < fringes[x])
                    return null;
                const crest = crests[x];
                const depth = (y - crest) / (rows - crest);
                const blade = (Chatto.scatter(x * 3.1 + Math.floor(y / (1 + depth * 3)) * 41) - 0.5) * 0.3;
                const roll = 0.1 * Math.sin((x / k * 0.05) + (y / k * 0.11));
                return root.grade(turf, 0.02 + Math.pow(depth, 0.62) * 0.74 + blade + roll, x, y);
            });
            const planted = [];
            for (let index = 0; index < 200; index++) {
                const x = Chatto.scatter(index + 300) * columns;
                const depth = Math.pow(Chatto.scatter(index + 500), 0.8);
                const y = root.ridge(x) + 4 + depth * (rows - root.ridge(x) - 6);
                if (planted.some(([otherX, otherY]) => Math.hypot(otherX - x, otherY - y) < Math.max(8, 11 * k)))
                    continue;
                planted.push([x, y]);
                root.paintDaisy(fill, Math.round(x), Math.round(y), depth > 0.62 ? 3 : depth > 0.25 ? 2 : 1);
            }
        }
    }

    Repeater {
        model: [
            { offset: 0.1, height: 74, size: 9, seed: 2 },
            { offset: 0.62, height: 64, size: 6, seed: 5 },
            { offset: 0.14, height: 34, size: 25, seed: 4 },
            { offset: 0.7, height: 22, size: 18, seed: 9 }
        ]
        delegate: Canvas {
            required property var modelData
            readonly property int size: Math.ceil(modelData.size * root.unit)
            readonly property real lap: 160 * root.unit
            readonly property int copies: Math.ceil(root.columns / lap) + 2
            readonly property var look: [root.ramp, size, copies, root.pixelSize]
            antialiasing: false
            smooth: false
            width: Math.ceil((copies - 1) * lap + size * 3.2) * root.pixelSize
            height: Math.ceil(size * 1.6) * root.pixelSize
            x: Math.round((root.wrap(modelData.offset + root.beat / 12, 1) - 1) * lap - size * 1.6) * root.pixelSize
            y: Math.round(modelData.height * root.unit - size * 1.2) * root.pixelSize
            onLookChanged: requestPaint()
            onPaint: {
                const context = getContext("2d");
                context.reset();
                const fill = Chatto.brush(context, root.pixelSize);
                const strokes = [];
                root.paintCloud((...stroke) => strokes.push(stroke), size * 1.6, size * 1.2, size, modelData.seed);
                for (let copy = 0; copy < copies; copy++) {
                    const shift = Math.round(copy * lap);
                    for (const [x, y, breadth, height, ink] of strokes)
                        fill(x + shift, y, breadth, height, ink);
                }
            }
        }
    }

    Repeater {
        model: root.cast.length
        delegate: Item {
            id: cat
            required property int index
            readonly property var member: root.cast[index] ?? root.cast[0]
            readonly property int breadth: Math.round(member.breadth)
            readonly property bool resting: root.vitals.asleep || member.mood === "asleep"
            readonly property real phase: member.phase ?? Chatto.scatter(member.x)
            readonly property var bound: root.leap(phase, member.breadth * member.spring * (0.6 + root.vitals.agitation * 0.8), resting)
            readonly property bool blinking: root.wrap(root.beat + phase * 9, 3) > 2.8
            readonly property string mood: resting ? "asleep" : root.stormy ? "worried" : member.mood ?? "happy"
            readonly property bool twitching: root.wrap(root.beat + phase * 17, 6) > 5.8

            Canvas {
                readonly property int span: Math.round(cat.breadth * 0.54) * 2
                readonly property real tall: Math.max(2, cat.breadth * 0.14)
                readonly property var look: [span, root.ramp, root.pixelSize]
                antialiasing: false
                smooth: false
                x: Math.round(cat.member.x - span / 2) * root.pixelSize
                y: Math.round(cat.member.base - tall * 0.55) * root.pixelSize
                width: span * root.pixelSize
                height: Math.ceil(tall) * root.pixelSize
                scale: 1 - Math.min(0.4, cat.bound.lift / cat.breadth)
                onLookChanged: requestPaint()
                onPaint: {
                    const context = getContext("2d");
                    context.reset();
                    Chatto.stamp(Chatto.brush(context, root.pixelSize), 0, 0, span, tall, (u, v, x, y) => {
                        const reach = Math.hypot(u * 2 - 1, v * 2 - 1);
                        return reach < 0.7 || reach < 1 && (x + y) % 2 === 0 ? root.ramp.turf[4] : null;
                    });
                }
            }
            Flipbook {
                id: pelt
                readonly property int across: Math.ceil(cat.breadth * 0.7) * 2
                readonly property int down: Math.ceil(cat.breadth * 1.24)
                x: Math.round(cat.member.x - across / 2) * root.pixelSize
                y: Math.round(cat.member.base - cat.bound.lift - down) * root.pixelSize
                width: across * root.pixelSize
                height: down * root.pixelSize
                pixelSize: root.pixelSize
                poses: 4
                pose: (cat.blinking ? 1 : 0) + (cat.twitching ? 2 : 0)
                look: [cat.mood, cat.breadth, cat.member.coat, cat.member.wear].join()
                transform: Scale {
                    origin.x: pelt.width / 2
                    origin.y: pelt.height
                    xScale: 2 - cat.bound.stretch
                    yScale: cat.bound.stretch
                }
                onDrawn: (context, pose) => {
                    const { coat, wear } = cat.member;
                    const mood = pose % 2 ? "asleep" : cat.mood;
                    Chatto.paint(context, root.pixelSize, { x: across / 2, base: down, breadth: cat.breadth, coat, wear, mood, twitch: pose >= 2 ? 0.03 : 0 });
                }
            }
        }
    }

    Flipbook {
        readonly property int tall: Math.ceil(12 * root.unit)
        y: root.rows * root.pixelSize - height
        width: root.width
        height: tall * root.pixelSize
        pixelSize: root.pixelSize
        poses: 7
        pose: Math.floor(root.time / 5) % poses
        look: [root.ramp, width]
        onDrawn: (context, pose) => {
            const fill = Chatto.brush(context, root.pixelSize);
            const tufts = Math.round(root.columns / root.unit / 5.3);
            for (let index = 0; index < tufts; index++) {
                const x = (index + Chatto.scatter(index + 7)) * root.columns / tufts;
                const height = Math.round((5 + Chatto.scatter(index + 80) * 6) * root.unit);
                root.paintTuft(fill, Math.round(x), tall - 1, height, 1.6 * Math.sin(pose / poses * Math.PI * 2 + x * 0.08), root.ramp.turf[[1, 3, 2][index % 3]]);
            }
        }
    }

    Repeater {
        model: root.vitals.asleep ? 0 : Math.max(0, Math.round(root.half / 6))
        delegate: Rectangle {
            required property int index
            readonly property real fall: root.wrap(root.beat / 12 * (1 + index % 2) + Chatto.scatter(index + 40), 1)
            x: Math.round(root.wrap((Chatto.scatter(index + 20) + fall) * root.columns + 6 * root.unit * Math.sin(root.beat * Math.PI * 2 / 3 + index), root.columns)) * root.pixelSize
            y: Math.round((0.25 + fall * 0.75) * root.rows) * root.pixelSize
            width: (Math.sin(root.beat * Math.PI * 4 / 3 + index) > 0 ? 2 : 1) * root.pixelSize
            height: root.pixelSize
            color: ["#ffffff", "#ffd1e6", "#ffe58e"][index % 3]
        }
    }

    Repeater {
        model: root.vitals.asleep ? [] : [
            { seed: 0, ink: "#ffffff", wing: "#ffd1e6" },
            { seed: 2.4, ink: "#fff08a", wing: "#ffb13d" }
        ]
        delegate: PixelSprite {
            required property var modelData
            readonly property real turn: root.beat * Math.PI / 3
            x: Math.round(root.columns / 2 + root.half * 0.72 * Math.sin(turn + modelData.seed) * root.unit - 3) * pixelSize
            y: Math.round((66 + 9 * Math.sin(turn * 3 + modelData.seed) - modelData.seed * 5) * root.unit - 2) * pixelSize
            pixelSize: root.pixelSize
            interval: 125
            color: modelData.ink
            highlight: modelData.wing
            inks: ({ "n": Chatto.night })
            frames: [
                ["##...##", "###n###", ".##n##.", ".oonoo.", ".o.n.o."],
                ["..#.#..", "..#n#..", "..#n#..", "..ono..", "...n..."]
            ]
        }
    }
}
