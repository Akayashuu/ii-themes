import QtQuick
import qs.modules.kit.core
import qs.modules.kit.overview
import qs.modules.kit.machines

Theme {
    id: theme
    card: "#08080c"
    accent: "#6dff8a"
    text: "#eaf5ec"

    readonly property var invaderFrames: [
        [
            "..#..#..",
            ".######.",
            "##e##e##",
            "########",
            ".#.##.#.",
            "#......#"
        ],
        [
            "..#..#..",
            ".######.",
            "##e##e##",
            "########",
            "..#..#..",
            ".#.##.#."
        ]
    ]

    readonly property var cannonFrames: [
        [
            "...#...",
            ".#####.",
            "#######"
        ]
    ]

    skin: Skin {
        plate: "#08080c"
        edge: "#2f9a4a"
        ink: theme.text
        dim: "#9dbfa5"
        glow: "#ffe27a"
        sky: "#ffffff"
        skyDim: "#a9c4b0"
        skyShade: Qt.alpha("#000000", 0.85)
        border: 3
        clearing: 232
        words: ({
            music: "Jukebox",
            day: Lang.tr("Wave"),
            tasks: Lang.tr("Missions"),
            promethee: "1UP Focus",
            level: Lang.tr("Wave"),
            apps: Lang.tr("Today's invaders"),
            crypto: Lang.tr("24 h bonus"),
            coins: Lang.tr("Tracked squadron"),
            portfolio: Lang.tr("Credits")
        })
    }

    Override {
        slot: "kit.meter"

        Item {
            id: squad
            required property real ratio
            required property color ink
            readonly property int count: Math.max(1, Math.floor(width / 10))
            readonly property int alive: Math.max(ratio > 0 ? 1 : 0, Math.round(ratio * count))

            Repeater {
                model: [
                    { from: 0, count: squad.alive, ink: squad.ink },
                    { from: squad.alive, count: squad.count - squad.alive, ink: "#26352a" }
                ]
                delegate: PixelSprite {
                    required property var modelData
                    x: modelData.from * 10
                    anchors.verticalCenter: squad.verticalCenter
                    pixelSize: 1
                    color: modelData.ink
                    inks: ({ "e": "#08080c" })
                    frames: [theme.invaderFrames[0].map(row => `${row}..`.repeat(Math.max(0, modelData.count)))]
                }
            }
        }
    }

    Override {
        slot: "kit.plate"

        Item {
            id: cabinet
            required property int place
            required property bool hot
            required property string title
            readonly property color neon: hot ? Style.alert : Style.skin.edge

            Rectangle {
                anchors.fill: parent
                anchors.leftMargin: 3
                anchors.rightMargin: 3
                color: cabinet.neon
            }
            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 3
                anchors.bottomMargin: 3
                color: cabinet.neon
            }
            Rectangle {
                anchors.fill: parent
                anchors.margins: 3
                color: "#08080c"
            }
        }
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: space
            readonly property bool crypto: module === "crypto"
            readonly property bool promethee: module === "promethee"
            readonly property int ground: vista ? snap(height - 45) : crypto ? Style.skin.clearing : promethee ? Style.skin.clearing - 14 : 387
            readonly property int unit: crypto ? 2 : 3
            readonly property int pitch: crypto ? 21 : vista ? 42 : 33
            readonly property int drop: vista ? 36 : crypto ? 17 : promethee ? 24 : 30
            readonly property int roof: vista ? 48 : crypto ? 100 : promethee ? 136 : 99
            readonly property int ranks: vista ? 6 : crypto ? 6 : promethee ? 2 : 4
            readonly property int sway: crypto ? 6 : vista ? 90 : 27
            readonly property int across: Math.floor((width - sway - 6) / pitch)
            readonly property int shift: Math.round(bounce(travel * (crypto ? 0.3 : 0.5), sway / 3)) * 3
            readonly property int salvo: 26
            readonly property int launch: Math.floor(travel / salvo) * salvo
            readonly property int muzzle: cannonAt(launch) + 9
            readonly property int target: undersideAt(muzzle)
            readonly property int flight: ground - 18 - Math.round((travel - launch) * 4) * 3
            readonly property var inks: ["#ff7ad9", "#ffe27a", "#6dff8a", "#5ee7ff", "#b28cff", "#ff9f5a"]

            function cannonAt(moment) {
                return 12 + Math.round(bounce(moment * 1.6, (width - 45) / 3)) * 3;
            }

            function manned(column, rank) {
                const middle = 3 + sway / 2 + (column + 0.5) * pitch;
                if (crypto)
                    return roof + rank * drop > surfaceAt(middle) + 3;
                if (promethee)
                    return rank * across + column < Math.max(1, Math.round(vitals.level * ranks * across));
                return rank < Math.ceil(levelAt(middle) * ranks - 0.12);
            }

            function undersideAt(x) {
                const column = Math.floor((x - shift - 3) / pitch);
                for (let rank = ranks - 1; rank >= 0; rank--) {
                    if (column >= 0 && column < across && manned(column, rank))
                        return roof + rank * drop + 6 * unit;
                }
                return -12;
            }

            PixelScene {
                anchors.fill: parent
                still: true
                vitals: space.vitals
                cue: space.outline
                onDrawn: context => {
                    paintStars(context, Math.round(space.width / 9), 29);
                    for (let x = 0; x < columns; x++) {
                        paintPixels(context, x, space.ground / 3, 1, space.asleep ? Style.muted : "#6dff8a");
                        if (scatter(x * 3 + 7) < 0.12)
                            paintPixels(context, x, space.ground / 3 + 2, 1, "#1f4a2a");
                    }
                }
            }

            Item {
                x: 3 + space.shift
                visible: !space.asleep

                Repeater {
                    model: 2
                    delegate: PixelScene {
                        required property int index
                        visible: Math.floor(space.beat / (space.stormy ? 3 : 6)) % 2 === index
                        width: space.across * space.pitch
                        height: space.roof + space.ranks * space.drop
                        pixelSize: space.unit
                        still: true
                        vitals: space.vitals
                        cue: space.outline
                        onDrawn: context => {
                            for (let column = 0; column < space.across; column++) {
                                for (let rank = 0; rank < space.ranks; rank++) {
                                    if (!space.manned(column, rank))
                                        continue;
                                    const ink = space.stormy ? Style.alert : space.inks[rank];
                                    context.save();
                                    context.translate(column * space.pitch, space.roof + rank * space.drop);
                                    paintSprite(context, theme.invaderFrames[(index + rank) % 2], 0, 0, { "#": ink, "e": "#08080c" }, ink);
                                    context.restore();
                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                visible: !space.asleep && space.flight > space.target && space.flight > 0
                x: space.muzzle
                y: space.flight
                width: 3
                height: 9
                color: "#ffe27a"
            }
            PixelSprite {
                visible: !space.asleep && space.target > 0 && space.flight <= space.target && space.flight > space.target - 54
                x: space.muzzle - 12
                y: space.target - 15
                pixelSize: 3
                color: "#ffffff"
                frames: [["#..#..#.", ".#...#..", "...#....", "##...##.", "...#....", ".#...#..", "#..#..#."]]
            }

            Repeater {
                model: space.asleep ? 0 : Math.max(1, space.stations)
                delegate: Rectangle {
                    required property int index
                    readonly property int fall: 100
                    readonly property real age: space.travel * 0.9 + index * 41
                    readonly property int perch: Math.floor(age / fall) * 137 + index * 251
                    readonly property int from: space.crypto ? 200 : space.roof + 40
                    x: Math.floor(space.wrap(perch, space.width - 30) / 3) * 3 + 15
                    y: from + space.snap(age % fall * 3)
                    visible: y < space.ground - 9
                    width: 3
                    height: 9
                    color: "#ff7ad9"
                }
            }

            PixelSprite {
                visible: !space.asleep && !space.crypto && !space.promethee
                x: space.snap(space.crossing(space.travel * 3, 900))
                y: space.vista ? 21 : 228
                pixelSize: 3
                color: "#ff5f6d"
                inks: ({ "e": "#ffe27a" })
                frames: [["....####....", "..########..", ".#e##ee##e#.", "############", "..##....##.."], ["....####....", "..########..", ".###e##e###.", "############", "..##....##.."]]
            }

            PixelSprite {
                x: space.asleep ? space.width / 2 - 12 : space.cannonAt(space.travel)
                y: space.ground - 15
                pixelSize: 3
                color: space.asleep ? Style.muted : "#6dff8a"
                frames: theme.cannonFrames
            }
        }
    }

    Override {
        slot: "machines.popup"

        MachineStage {
            radius: 6

            MachineWorld {
                id: arcade
                implicitHeight: 432

                PixelText {
                    x: 15
                    y: 12
                    color: "#ff5f6d"
                    text: "SCORE"
                }
                PixelText {
                    x: 15
                    y: 33
                    pixelSize: 4
                    color: arcade.tone(arcade.lead, "#ffffff")
                    text: arcade.lead.headline.value
                }
                KitLabel {
                    x: 15
                    y: 69
                    font.pixelSize: 11
                    text: `${arcade.lead.headline.unit} ${arcade.lead.caption}`
                }
                Column {
                    anchors.right: parent.right
                    anchors.rightMargin: 15
                    y: 12
                    spacing: 5
                    Repeater {
                        model: arcade.others.slice(0, 2)
                        delegate: Column {
                            id: rival
                            required property var modelData
                            anchors.right: parent.right
                            spacing: 1
                            PixelText {
                                anchors.right: parent.right
                                color: "#ff5f6d"
                                text: rival.modelData.metric === "cpu" ? rival.modelData.label : `HI-${rival.modelData.label.toUpperCase()}`
                            }
                            KitLabel {
                                anchors.right: parent.right
                                color: arcade.tone(rival.modelData, "#ffffff")
                                text: rival.modelData.summary
                            }
                        }
                    }
                }

                PixelText {
                    visible: arcade.asleep
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 216
                    pixelSize: 4
                    color: Style.alert
                    text: "GAME OVER"
                }

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 258
                    spacing: 15
                    Repeater {
                        model: arcade.disks.slice(0, 3)
                        delegate: Item {
                            id: bunker
                            required property var modelData
                            required property int index
                            width: 84
                            height: 84
                            PixelScene {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: 72
                                height: 42
                                still: true
                                vitals: arcade.vitals
                                cue: String(Math.round(bunker.modelData.ratio * 40))
                                onDrawn: context => {
                                    const wear = bunker.modelData.ratio * 0.62;
                                    for (let y = 0; y < 14; y++) {
                                        for (let x = 0; x < 24; x++) {
                                            const corner = x + y < 4 || 23 - x + y < 4;
                                            const door = y > 9 && x > 7 && x < 16;
                                            const bitten = scatter(Math.floor(x / 2) * 7 + Math.floor(y / 2) * 31 + bunker.index) < wear * (1.35 - y / 14);
                                            if (!corner && !door && !bitten)
                                                paintPixels(context, x, y, 1, bunker.modelData.warning ? Style.alert : asleep ? Style.muted : "#6dff8a");
                                        }
                                    }
                                }
                            }
                            KitLabel {
                                anchors.horizontalCenter: parent.horizontalCenter
                                y: 48
                                font.pixelSize: 11
                                font.weight: Font.Bold
                                text: bunker.modelData.label
                            }
                            KitLabel {
                                anchors.horizontalCenter: parent.horizontalCenter
                                y: 64
                                font.pixelSize: 11
                                color: arcade.tone(bunker.modelData, Style.neutral)
                                text: bunker.modelData.figures.join(" / ")
                            }
                        }
                    }
                }
                PixelText {
                    x: 15
                    y: 402
                    text: arcade.machine.name
                }
                PixelText {
                    anchors.right: parent.right
                    anchors.rightMargin: 15
                    y: 402
                    color: "#ffe27a"
                    text: arcade.asleep ? "INSERT COIN" : arcade.machine.batteryVisible ? `CREDIT ${arcade.machine.battery.percentage}` : "CREDIT 99"
                }
            }
        }
    }

    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                const frame = invaderFrames[lit ? Math.floor(time / 4) % 2 : 0];
                const hop = lit && time % 16 < 8 ? 1 : 0;
                frame.forEach((row, line) => {
                    for (let column = 0; column < row.length; column++) {
                        if (row[column] !== ".")
                            paintBlock(context, 3 + column * 2, 1 + line * 2 + hop, 2, 2, row[column] === "e" ? (lit ? "#ff4f6a" : ground) : lit ? "#6dff8a" : "#5f8068");
                    }
                });
                if (lit && time % 12 < 7)
                    paintBlock(context, 11, 14 + time % 12 % 4, 1, 2, "#ffffff");
            }
        }
    }

    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                const phase = time % 60;
                const squeeze = phase < 12 ? Math.abs(Math.cos(phase / 12 * Math.PI)) : 1;
                const half = Math.max(1, Math.round(8 * squeeze));
                for (let y = -8; y <= 8; y++) {
                    const girth = Math.floor(Math.sqrt(70 - y * y) * half / 8);
                    for (let x = -girth; x <= girth; x++) {
                        const rim = Math.abs(x) >= girth - 1 || Math.abs(y) > 6;
                        paintPixels(context, centre + x, middle + y, 1, rim ? (x + y > 0 ? "#b8791a" : "#fff3b8") : "#ffd23c");
                    }
                }
                if (squeeze > 0.8)
                    engrave(context, "#7a4a00");
            }
        }
    }

    Override {
        slot: "bar.world"

        BarWorld {
            readonly property var hordes: ["#ff7ad9", "#ffe27a", "#6dff8a", "#5ee7ff", "#b28cff"]
            readonly property int ranks: Math.max(2, Math.min(7, Math.floor((upper.height - 8) / 9)))
            readonly property int muzzle: lower.bottom - 7

            onSettled: context => sprinkle(context, 60, 9, over("#ffffff", 0.4), "#ffffff")
            onDrawn: context => {
                const beat = Math.floor(time / 5);
                const march = Math.round(bounce(beat, 4));
                const cannon = 4 + Math.round(bounce(time * 0.4, 18));
                for (let rank = 0; rank < ranks; rank++) {
                    const ink = hordes[rank % hordes.length];
                    for (let lane = 0; lane < 3; lane++) {
                        const wave = Math.floor((time + rank * 7 + lane * 23) / 90);
                        const struck = wrap(time + rank * 7 + lane * 23, 90);
                        const x = march + lane * 9 + 1;
                        const y = upper.top + 4 + rank * 9;
                        if (scatter(wave * 5 + rank * 3 + lane) > 0.85 && struck < 45) {
                            if (struck < 8)
                                paintSprite(context, ["#..#..#", ".#...#.", "...#...", ".#...#.", "#..#..#"], x, y, { "#": "#ffffff" }, "#ffffff");
                            continue;
                        }
                        paintSprite(context, invaderFrames[(beat + rank) % 2], x, y, { "#": ink, "e": Style.card }, ink);
                    }
                }
                for (let shot = 0; shot < 4; shot++) {
                    const flight = wrap(time * 3 + shot * 60, Math.max(60, muzzle - upper.bottom));
                    paintBlock(context, 7 + Math.floor(scatter(shot + Math.floor(time / 40)) * 20), muzzle - flight, 1, 4, "#ffffff");
                    const bomb = wrap(time * 1.4 + shot * 47, Math.max(60, muzzle - upper.bottom));
                    paintBlock(context, 4 + shot * 7 + (Math.floor(time / 3) % 2), upper.bottom + bomb, 1, 3, "#ff5f6d");
                }
                for (const x of [3, 19]) {
                    paintSprite(context, ["..######..", ".########.", "##########", "##########", "###....###", "##......##"], x, muzzle - 13, { "#": "#6dff8a" }, "#6dff8a");
                }
                paintSprite(context, cannonFrames[0], cannon, muzzle, { "#": "#6dff8a" }, "#d9ffe2");
                paintPixels(context, 0, lower.bottom - 1, columns, "#6dff8a");
            }
        }
    }

    scene: PixelScene {
        property real marched: 0
        readonly property int fleet: 16
        readonly property int alive: asleep ? 0 : Math.max(1, Math.round(level * fleet))
        readonly property int cannon: Math.floor(4 + bounce(marched * 1.3, columns - 15))

        function paintFleet(context) {
            const shift = Math.floor(bounce(marched * 0.5, 9));
            for (let index = 0; index < alive; index++) {
                const lane = index % 8;
                const rank = Math.floor(index / 8);
                const invader = invaderFrames[Math.floor(marched / 4 + rank) % 2];
                const ink = stormy ? tint : ["#6dff8a", "#ff7ad9"][rank];
                paintSprite(context, invader, shift + lane * 10 + 1, 1 + rank * 7, { "#": ink, "e": Style.card }, ink);
            }
        }

        function paintShots(context) {
            const flight = rows - 4;
            for (let shot = 0; shot < 2; shot++) {
                const age = wrap(marched * 1.6 + shot * flight / 2, flight);
                const origin = Math.floor(4 + bounce((marched - age / 1.6) * 1.3, columns - 15)) + 3;
                if (age < flight - 13)
                    paintBlock(context, origin, rows - 5 - age, 1, 2, "#ffe27a");
            }
            const bomb = wrap(marched * 0.7, 16);
            paintBlock(context, 8 + Math.floor(scatter(Math.floor(marched * 0.7 / 16)) * 74), 13 + bomb, 1, 2, "#ff7ad9");
        }

        onAdvanced: marched += asleep ? 0 : 0.3 + agitation * 1.8
        onDrawn: context => {
            paintStars(context, 18, 29);
            if (!asleep) {
                paintShots(context);
                paintFleet(context);
            }
            paintSprite(context, cannonFrames[0], asleep ? 42 : cannon, rows - 4, { "#": tint }, tint);
            paintBlock(context, 0, rows - 1, columns, 1, blend(Style.card, tint, 0.5));
            if (asleep)
                paintSnore(context, 51, rows - 8);
        }
    }

    Override {
        slot: "overview.realm"

        Tubes {
            game: "invaders"
        }
    }
}
