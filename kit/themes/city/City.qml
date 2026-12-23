import QtQuick
import qs.modules.kit.core
import qs.modules.kit.machines
import qs.modules.kit.overview

Theme {
    id: theme
    card: "#120d1f"
    accent: "#c084ff"
    text: "#f0e6fa"
    focalHeight: 135
    skyline: 0.74

    readonly property var carFrames: [
        [
            "....#####.....",
            "...#ww#ww#....",
            ".############.",
            "##############",
            "..oo.....oo..."
        ]
    ]

    skin: Skin {
        frame: ["#ff4fa0", "#c084ff", "#5ee7ff"]
        plate: Qt.alpha("#0d0918", 0.92)
        edge: "#5ee7ff"
        ink: "#ffffff"
        dim: "#b6a3dc"
        glow: "#5ee7ff"
        sky: "#ffffff"
        skyDim: "#ff9cc8"
        skyShade: "#8a1f5c"
        padding: 12
        clearing: 258
        words: ({
            music: Lang.tr("Car radio"),
            day: Lang.tr("The ride"),
            tasks: Lang.tr("Missions"),
            promethee: "Night shift",
            level: Lang.tr("Floor"),
            apps: Lang.tr("Tonight's signs"),
            crypto: Lang.tr("24 h skyline"),
            coins: Lang.tr("Watched neons"),
            portfolio: Lang.tr("Casino safe")
        })
    }

    readonly property var neon: ["#ff5fa2", "#5ee7ff", "#ffc15e", "#a0ff8a", "#c084ff", "#ff8a5e"]

    Override {
        slot: "kit.backdrop"

        World {
            id: skyline
            readonly property bool wired: module === "machines"
            readonly property int street: snap(wired ? height - 57 : Style.skin.clearing - 39)
            horizon: wired ? street - 120 : module === "promethee" ? 178 : 147
            swing: wired ? 60 : module === "promethee" ? 30 : 102

            PixelScene {
                anchors.fill: parent
                still: true
                vitals: skyline.vitals
                cue: skyline.outline
                onDrawn: context => {
                    const street = skyline.street / 3;
                    const haze = [0, 0.12, 0.26, 0.42].map(strength => blend(Style.card, asleep ? Style.muted : stormy ? Style.alert : "#ff5fa2", strength));
                    for (let y = 0; y < street; y++) {
                        for (let x = 0; x < columns; x += 2)
                            paintPixels(context, x, y, 2, haze[Math.min(3, Math.floor(y / street * 3 + dither(x >> 1, y)))]);
                    }
                    paintStars(context, Math.round(columns / 3.3), 5, 50);
                    const sun = skyline.wired ? 27 : 22;
                    const noon = Math.round(columns * (skyline.wired ? 0.5 : skyline.module === "promethee" ? 0.76 : 0.6));
                    const altitude = skyline.wired ? 51 : 40;
                    for (let y = -sun; y <= sun; y++) {
                        const half = Math.floor(Math.sqrt(sun * sun - y * y));
                        if (y > 0 && y % 6 < 1 + y / 8)
                            continue;
                        for (let x = -half; x <= half; x++)
                            paintPixels(context, noon + x, altitude + y, 1, (y + sun) / (sun * 2) > dither(x + 64, y + 64) ? faded("#ff5fa2") : faded("#ffc15e"));
                    }
                    for (let x = 0, block = 0; x < columns; block++) {
                        const breadth = 7 + Math.floor(scatter(block + 3) * 6);
                        const tall = skyline.wired ? 24 + Math.floor(scatter(block + 17) * 26) : street - Math.round(skyline.surfaceAt(x * 3) / 3) + 1 + Math.floor(scatter(block + 17) * 7);
                        paintBlock(context, x, street - tall, breadth, tall, blend(Style.card, "#7a4fb0", 0.3));
                        if (block % 3 === 0)
                            paintBlock(context, x + 3, street - tall - 4, 1, 4, blend(Style.card, "#7a4fb0", 0.3));
                        x += breadth;
                    }
                    if (skyline.vista || !skyline.wired)
                        paintTowers(context, street);
                    paintBlock(context, 0, street, columns, rows - street, "#0a0713");
                    if (!skyline.wired)
                        paintGrid(context, street + 8);
                    paintPixels(context, 0, street, columns, asleep ? Style.muted : "#c084ff");
                    for (let x = 3; x < columns; x += 12)
                        paintBlock(context, x, street + 6, 6, 1, "#6b5a8c");
                }

                function paintTowers(context, street) {
                    const count = Math.round(columns / 7);
                    for (let index = 0; index < count; index++) {
                        const x = Math.round(index * columns / count);
                        const breadth = Math.round((index + 1) * columns / count) - x - 1;
                        const jitter = skyline.module === "promethee" ? Math.round(scatter(index + 70) * 14 - 7) : 0;
                        const roof = Math.round(skyline.surfaceAt((x + breadth / 2) * 3) / 3) + jitter;
                        const hue = faded(stormy ? Style.alert : theme.neon[index % theme.neon.length]);
                        paintBlock(context, x, roof, breadth, street - roof, "#0d0918");
                        paintBlock(context, x, roof, breadth, 1, hue);
                        paintBlock(context, x, roof, 1, street - roof, blend("#0d0918", hue, 0.45));
                        for (let y = roof + 3; y < street - 1; y += 3) {
                            for (let column = x + 2; column < x + breadth - 1; column += 2) {
                                const lit = !asleep && scatter(index * 97 + y * 13 + column) < 0.55;
                                paintBlock(context, column, y, 1, 2, lit ? blend("#0d0918", hue, 0.35 + scatter(column + y) * 0.6) : "#1a1430");
                            }
                        }
                    }
                }

                function paintGrid(context, top) {
                    const ink = asleep ? "#2a2438" : "#5b2a72";
                    const depth = rows - top;
                    for (let line = 0; line < 12; line++)
                        paintPixels(context, 0, top + Math.round(depth * Math.pow(line / 12, 1.8)), columns, ink);
                    for (let ray = -14; ray <= 14; ray++) {
                        for (let y = top; y < rows; y++)
                            paintPixels(context, Math.round(columns / 2 + ray * (5 + (y - top) * 0.16)), y, 1, ink);
                    }
                }
            }

            PixelSprite {
                pixelSize: 3
                interval: 480
                color: "#54428a"
                highlight: "#ff5f6d"
                inks: ({ "w": "#5ee7ff", "g": "#ffc15e" })
                x: skyline.snap(skyline.asleep ? skyline.width * 0.7 : skyline.crossing(skyline.travel * -0.7 + skyline.width * 0.72, implicitWidth))
                y: skyline.wired ? 78 : 93
                frames: [["...##########....", ".##############.#", "################o", ".##############.#", "...##########....", "......wwww......."], ["...##########....", ".##############.#", "################g", ".##############.#", "...##########....", "......wwww......."]]
            }

            Repeater {
                model: Math.max(3, Math.round(skyline.width / 120))
                delegate: PixelSprite {
                    required property int index
                    readonly property bool homeward: index % 2 === 1
                    readonly property real speed: homeward ? -2.6 - index * 0.2 : 4.2 + index * 0.3
                    pixelSize: 3
                    x: skyline.snap(skyline.crossing((skyline.asleep ? 0 : skyline.travel * speed) + index * 151 + 40, implicitWidth))
                    y: skyline.street + (homeward ? 3 : 21)
                    mirrored: homeward
                    color: ["#e2476f", "#ffc15e", "#5e8bff", "#a0ff8a"][index % 4]
                    highlight: "#3a3048"
                    inks: ({ "w": skyline.asleep ? "#2a2438" : "#9fe8ff", "l": skyline.asleep ? "#3a3048" : "#fff3b0", "t": skyline.asleep ? "#3a3048" : "#ff4658" })
                    frames: [["....#####......", "...#ww#ww#.....", "t############l.", "##############l", "..oo.....oo...."]]
                }
            }
        }
    }

    Override {
        slot: "kit.plate"

        Rectangle {
            id: sign
            required property int place
            required property bool hot
            required property string title
            readonly property color tube: hot ? Style.alert : theme.neon[(place + 1) % theme.neon.length]
            color: "transparent"
            border.width: 3
            border.color: Qt.alpha(tube, 0.28)
            radius: 6

            Rectangle {
                anchors.fill: parent
                anchors.margins: 2
                radius: 4
                color: Style.skin.plate
                border.width: 2
                border.color: sign.tube

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 2
                    radius: 2
                    color: "transparent"
                    border.width: 1
                    border.color: Qt.alpha(sign.tube, 0.35)
                }
            }
        }
    }

    Override {
        slot: "kit.meter"

        PixelSprite {
            id: panes
            required property real ratio
            required property color ink
            readonly property int count: Math.max(1, Math.floor((width + 3) / 9))
            readonly property int lit: ratio > 0 ? Math.max(1, Math.round(ratio * count)) : 0
            readonly property string storey: Array.from({ length: count }, (unused, index) => index < lit ? "##." : "oo.").join("")
            pixelSize: 3
            color: ink
            highlight: Qt.alpha(ink, 0.18)
            frames: [[storey, storey.replace(/[#o]/g, "."), storey]]
        }
    }

    Override {
        slot: "machines.popup"

        MachineStage {
            radius: 12

            MachineWorld {
                id: downtown
                implicitWidth: 336
                implicitHeight: 408
                readonly property int street: height - 57
                readonly property int plot: Math.floor((width / 3 - 4) / Math.max(1, readings.length))

                function roof(reading) {
                    return 27 + Math.round(reading.ratio * 42);
                }

                PixelScene {
                    width: parent.width
                    height: downtown.street
                    still: true
                    cue: downtown.readings.map(reading => downtown.roof(reading)).join()
                    vitals: downtown.vitals
                    onDrawn: context => downtown.readings.forEach((reading, index) => {
                        const x = 2 + index * downtown.plot;
                        const breadth = downtown.plot - 2;
                        const tall = downtown.roof(reading);
                        const hue = asleep ? Style.muted : reading.warning ? Style.alert : theme.neon[index % 6];
                        paintBlock(context, x, rows - tall, breadth, tall, "#0d0918");
                        paintBlock(context, x, rows - tall, breadth, 1, hue);
                        paintBlock(context, x, rows - tall, 1, tall, blend("#0d0918", hue, 0.55));
                        paintBlock(context, x + breadth - 1, rows - tall, 1, tall, blend("#0d0918", hue, 0.25));
                        for (let y = rows - tall + 3; y < rows - 3; y += 3) {
                            for (let column = x + 2; column < x + breadth - 2; column += 3) {
                                const lit = !asleep && scatter(index * 97 + y * 13 + column) < 0.25 + reading.ratio * 0.6;
                                paintBlock(context, column, y, 2, 2, lit ? blend("#0d0918", hue, 0.35 + scatter(column + y) * 0.6) : "#1a1430");
                            }
                        }
                    })
                }

                Repeater {
                    model: downtown.readings
                    delegate: Rectangle {
                        id: sign
                        required property var modelData
                        required property int index
                        readonly property color hue: downtown.asleep ? Style.muted : downtown.tone(modelData, theme.neon[index % 6])
                        readonly property bool flickering: downtown.beat % 70 === index * 9 || downtown.beat % 70 === index * 9 + 2
                        width: (downtown.plot - 2) * 3
                        x: 6 + index * downtown.plot * 3
                        y: downtown.street - downtown.roof(modelData) * 3 - height - 3
                        height: 39
                        color: "#e60d0918"
                        opacity: flickering ? 0.5 : 1
                        KitLabel {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 3
                            width: Math.min(implicitWidth, sign.width - 2)
                            elide: Text.ElideMiddle
                            font.pixelSize: 10
                            font.weight: Font.Bold
                            color: "#ffffff"
                            text: sign.modelData.label
                        }
                        PixelText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 19
                            color: sign.hue
                            shade: "#cc0d0918"
                            text: sign.width < 60 ? String(Math.round(sign.modelData.ratio * 100)) : downtown.share(sign.modelData).replace(/\s/g, "")
                        }
                    }
                }

                Column {
                    x: 15
                    y: 15
                    spacing: 6
                    PixelText {
                        color: "#ff8fc0"
                        shade: "#8a1f5c"
                        text: downtown.machine.name
                    }
                    Row {
                        spacing: 6
                        PixelText {
                            pixelSize: 4
                            color: downtown.tone(downtown.lead, "#ffffff")
                            shade: "#c0327a"
                            text: downtown.lead.headline.value
                        }
                        KitLabel {
                            y: 13
                            font.pixelSize: 11
                            text: `${downtown.lead.headline.unit} ${downtown.lead.caption}`
                        }
                    }
                }
                PixelText {
                    anchors.right: parent.right
                    anchors.rightMargin: 15
                    y: 15
                    color: "#5ee7ff"
                    text: downtown.asleep ? Lang.tr("blackout") : downtown.machine.status
                }
                KitLabel {
                    anchors {
                        bottom: parent.bottom
                        bottomMargin: 3
                        horizontalCenter: parent.horizontalCenter
                    }
                    width: parent.width - 24
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    font.pixelSize: 10
                    color: "#b6a3dc"
                    text: [...downtown.others, ...downtown.disks].filter(reading => reading.figures.length > 1).map(reading => reading.figures.join("/")).join("   ")
                }
            }
        }
    }

    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                const buzz = lit && (time % 41 === 3 || time % 41 === 5);
                const tubes = lit && !buzz ? ["#ff5fa2", "#5ee7ff"] : ["#5e3350", "#2f4f63"];
                stamp(context, [
                    ".......#.......",
                    ".......##......",
                    "......#..#.....",
                    ".....#...#.....",
                    "....#....#..#..",
                    "...#.....#.##..",
                    "...#......#..#.",
                    "..#.....o....#.",
                    "..#....oo.....#",
                    ".#....o..o....#",
                    ".#...o...o....#",
                    ".#...o....o...#",
                    "..#..o....o..#.",
                    "..##..o..o..##.",
                    "....##....##...",
                    "......####....."
                ], 3, 1, { "#": tubes[0], "o": tubes[1] });
            }
        }
    }

    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                const hue = ["#5ee7ff", "#c084ff", "#ff5fa2"][Math.floor(time / 9) % 3];
                disc(context, 8, distance => distance > 7.4 ? hue : distance > 6.4 ? over(hue, 0.35) : over("#1a1030", 0.9));
                for (let step = 0; step < 3; step++)
                    paintPixels(context, centre + Math.round(8 * Math.cos(time * 0.3 - step * 0.13)), middle + Math.round(8 * Math.sin(time * 0.3 - step * 0.13)), 1, "#ffffff");
                engrave(context, "#ffffff");
            }
        }
    }

    Override {
        slot: "bar.world"

        BarWorld {
            readonly property var towers: [{ x: 0, breadth: 10, share: 0.62, ink: 0 }, { x: 11, breadth: 11, share: 0.9, ink: 1 }, { x: 23, breadth: 9, share: 0.46, ink: 4 }]

            function roofOf(tower) {
                return lower.bottom - Math.round(lower.height * tower.share);
            }

            onSettled: context => {
                sprinkle(context, 40, 5, over(Style.text, 0.4), Style.text);
                const middle = upper.middle;
                const radius = Math.min(14, Math.floor(upper.height / 2) - 2);
                for (let y = -radius; y <= radius; y++) {
                    const half = Math.floor(Math.sqrt(radius * radius - y * y));
                    const share = (y + radius) / (radius * 2);
                    if (share > 0.45 && (y + radius) % 5 < 1 + Math.floor((share - 0.45) * 5))
                        continue;
                    paintPixels(context, centre - half, middle + y, half * 2 + 1, blend("#ffd75e", "#ff3f8f", share));
                }
                for (const tower of towers) {
                    const roof = roofOf(tower);
                    paintBlock(context, tower.x, roof, tower.breadth, lower.bottom + 8 - roof, over("#2b1d4d", 0.9));
                    paintBlock(context, tower.x, roof, tower.breadth, 1, neon[tower.ink]);
                    paintBlock(context, tower.x, roof, 1, lower.bottom + 8 - roof, neon[tower.ink]);
                    paintBlock(context, tower.x + Math.floor(tower.breadth / 2), roof - 5, 1, 5, neon[tower.ink]);
                }
            }
            onDrawn: context => {
                towers.forEach((tower, index) => {
                    const roof = roofOf(tower);
                    if (time % 16 < 8)
                        paintBlock(context, tower.x + Math.floor(tower.breadth / 2), roof - 6, 1, 1, "#ff4658");
                    for (let y = roof + 3; y < lower.bottom; y += 4) {
                        for (let x = 2; x < tower.breadth - 2; x += 3) {
                            const mood = scatter(x * 7 + y * 13 + index + Math.floor((time + y * 5) / 70));
                            if (mood < 0.35 + agitation * 0.6)
                                paintBlock(context, tower.x + x, y, 2, 2, mood < 0.1 ? "#ffffff" : mood < 0.24 ? "#ffe08a" : neon[tower.ink]);
                        }
                    }
                });
                for (const [height, speed, phase, ink] of [[4, 0.6, 0, "#e2476f"], [upper.height - 9, 0.42, 55, "#3fa9f5"]]) {
                    const flight = patrol(14, speed, phase);
                    const car = carFrames[Math.floor(time / 2) % carFrames.length].slice(0, 4);
                    paintSprite(context, flight.back ? mirrored(car) : car, flight.x, upper.top + height, { "#": ink, "w": "#9fe8ff", "o": "#5ee7ff" }, "#ffd0e0");
                    for (let step = 0; step < 6; step++)
                        paintPixels(context, flight.back ? flight.x + 15 + step * 2 : flight.x - 2 - step * 2, upper.top + height + 2, 1, Qt.alpha("#5ee7ff", 0.9 - step * 0.14));
                }
            }
        }
    }

    Override {
        slot: "overview.realm"

        Skyline {
            neon: theme.neon
            cars: theme.carFrames
        }
    }

    scene: PixelScene {
        property real driven: 10
        readonly property int street: rows - 4
        readonly property int sunRadius: 12
        readonly property int middle: Math.round(columns / 2)
        readonly property color wall: blend(Style.card, Style.accent, 0.2)
        readonly property color dusk: asleep ? Style.muted : stormy ? Style.alert : "#ff5fa2"
        readonly property color dawn: asleep ? Style.neutral : "#ffc15e"
        readonly property var buildings: {
            const blocks = [];
            for (let x = 0, index = 0; x < columns; index++) {
                const breadth = 6 + Math.floor(scatter(index + 3) * 5);
                const distance = Math.abs(x + breadth / 2 - middle) / middle;
                blocks.push({ x, breadth, height: Math.round(4 + distance * 9 + scatter(index + 17) * 5) });
                x += breadth + 1;
            }
            return blocks;
        }

        function paintSun(context) {
            const centre = street - 9;
            for (let y = -sunRadius; y <= sunRadius; y++) {
                const half = Math.floor(Math.sqrt(sunRadius * sunRadius - y * y));
                const slit = y > 0 && (y + Math.floor(time / 12)) % 4 === 0;
                if (centre + y < 0 || centre + y >= street || half < 1 || slit)
                    continue;
                for (let x = -half; x <= half; x++) {
                    const warmth = (y + sunRadius) / (sunRadius * 2);
                    paintPixels(context, middle + x, centre + y, 1, warmth > dither(middle + x, y + 16) ? dusk : dawn);
                }
            }
        }

        function paintBuildings(context) {
            buildings.forEach(({ x, breadth, height }, block) => {
                for (let y = street - height; y < street; y++)
                    paintPixels(context, x, y, breadth, wall);
                for (let y = street - height + 2; y < street - 1; y += 2) {
                    for (let column = x + 1; column < x + breadth - 1; column += 2) {
                        const seed = block * 97 + y * 13 + column;
                        const flicker = scatter(seed + Math.floor((time + seed) / 60)) * 0.12;
                        const lit = !asleep && scatter(seed) + flicker < level;
                        paintPixels(context, column, y, 1, lit ? (stormy ? Style.alert : dawn) : Style.card);
                    }
                }
            });
        }

        function paintStreet(context) {
            paintPixels(context, 0, street, columns, tint);
            for (let y = street + 1; y < rows; y++)
                paintPixels(context, 0, y, columns, blend(Style.card, Style.track, 0.6));
            for (let x = 2; x < columns; x += 8)
                paintPixels(context, x, rows - 1, 4, Style.muted);
        }

        function paintCar(context) {
            const car = carFrames[0];
            const lane = columns + car[0].length + 12;
            const x = asleep ? 16 : Math.floor(driven % lane) - car[0].length;
            const y = rows - 1 - car.length + (awake && time % 8 === 0 ? -1 : 0);
            if (awake) {
                for (let step = 0; step < 11; step++) {
                    for (let line = 2; line < 4; line++) {
                        if (1 - step / 11 > dither(x + step + 32, line))
                            paintPixels(context, x + car[0].length + step, y + line, 1, "#ffe9a8");
                    }
                }
            }
            paintSprite(context, car, x, y, { "#": "#e2476f", "w": asleep ? "#2a2438" : "#9fe8ff", "o": "#08060d" }, "#ff8fab");
            if (asleep)
                paintSnore(context, x + 15, y - 1);
        }

        onAdvanced: driven += 0.4 + agitation * 3
        onDrawn: context => {
            paintSun(context);
            paintBuildings(context);
            paintStreet(context);
            paintCar(context);
        }
    }
}
