import QtQuick
import qs.modules.kit.core
import qs.modules.kit.overview
import qs.modules.kit.machines

Theme {
    id: theme
    card: "#0a0a0a"
    accent: "#f0f0f0"
    text: "#f0f0f0"
    focalHeight: 168

    skin: Skin {
        plate: "#0a0a0a"
        edge: theme.text
        ink: theme.text
        dim: "#a4a4a4"
        glow: "#ffffff"
        sky: "#ffffff"
        skyDim: "#a4a4a4"
        skyShade: Qt.alpha("#0a0a0a", 0.9)
        border: 3
        words: ({
            music: Lang.tr("Beep boop"),
            day: Lang.tr("Round"),
            tasks: Lang.tr("Balls in play"),
            promethee: Lang.tr("Rally"),
            level: Lang.tr("Set"),
            apps: Lang.tr("Scoreboard"),
            crypto: Lang.tr("Match point"),
            coins: Lang.tr("Ranking"),
            portfolio: Lang.tr("Jackpot")
        })
    }

    component Rail: Item {
        id: rail
        property real ratio: 0
        property color ink: Style.text
        height: 9

        Rectangle {
            y: 3
            width: parent.width
            height: 3
            color: "#3a3a3a"
        }
        Rectangle {
            y: 3
            width: ball.x
            height: 3
            color: rail.ink
        }
        Rectangle {
            id: ball
            x: Math.round(Math.max(0, Math.min(1, rail.ratio)) * (rail.width - 9))
            width: 9
            height: 9
            color: rail.ink
        }
    }

    Override {
        slot: "kit.meter"

        Item {
            id: meter
            required property real ratio
            required property color ink

            Rail {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                ratio: meter.ratio
                ink: meter.ink
            }
        }
    }

    Override {
        slot: "kit.plate"

        Rectangle {
            required property int place
            required property bool hot
            required property string title
            color: "#0a0a0a"
            border.width: 3
            border.color: hot ? Style.alert : Style.text
        }
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: court
            readonly property bool crypto: module === "crypto"
            readonly property bool promethee: module === "promethee"
            readonly property int roof: vista ? 36 : crypto ? 87 : promethee ? 135 : 33
            readonly property int floor: vista ? snap(height - 42) : crypto ? 210 : promethee ? 195 : 279
            readonly property int racket: vista ? 84 : promethee ? 21 : crypto ? 33 : 51
            readonly property real rally: travel * 7
            readonly property point ball: ballAt(rally)
            readonly property color chalk: asleep ? "#5a5a5a" : Style.text

            function ballAt(moment) {
                if (asleep)
                    return Qt.point(snap(width / 2 - 4), snap((roof + floor) / 2));
                const x = snap(bounce(moment, width - 57)) + 24;
                const y = crypto ? surfaceAt(x + 4) - 3 : roof + 9 + bounce(moment * 0.57 + 40, floor - roof - 21);
                return Qt.point(x, snap(y));
            }

            function racketAt(near) {
                const middle = (roof + floor) / 2;
                const idle = middle + (floor - roof) * 0.12 * Math.sin(beat * 0.05);
                const target = asleep ? middle : near ? ball.y : idle + (ball.y - idle) * 0.4;
                return snap(Math.max(roof + 9, Math.min(floor - racket - 3, target - racket / 2 + 6)));
            }

            PixelScene {
                anchors.fill: parent
                still: true
                vitals: court.vitals
                cue: court.outline
                onDrawn: context => {
                    if (!court.crypto)
                        paintBlock(context, 0, court.roof / 3, columns, 2, court.chalk);
                    paintBlock(context, 0, court.floor / 3, columns, 2, court.chalk);
                    for (let y = court.roof / 3 + 4; y < court.floor / 3 - 1; y += 7)
                        paintBlock(context, Math.floor(columns / 2) - 1, y, 2, 4, "#5a5a5a");
                    if (!court.crypto)
                        return;
                    for (let x = 0; x < columns; x += 3) {
                        const top = Math.round(court.surfaceAt(x * 3 + 3) / 3) + 3;
                        paintBlock(context, x, top, 2, Math.max(0, court.floor / 3 - 1 - top), "#262626");
                    }
                }
            }

            Repeater {
                model: [0, 1]
                delegate: Rectangle {
                    required property int index
                    x: index ? court.width - 21 : 12
                    y: court.racketAt(index ? court.ball.x > court.width * 0.55 : court.ball.x < court.width * 0.45)
                    width: 9
                    height: court.racket
                    color: court.chalk
                }
            }
            Repeater {
                model: court.asleep ? 1 : 5
                delegate: Rectangle {
                    required property int index
                    readonly property point spot: index ? court.ballAt(court.rally - index * 14) : court.ball
                    x: spot.x
                    y: spot.y
                    z: -index
                    width: 9
                    height: 9
                    opacity: 1 - index * 0.2
                    color: court.stormy ? Style.alert : court.chalk
                }
            }
        }
    }

    Override {
        slot: "machines.popup"

        MachineStage {
            radius: 0
            gap: 0

            MachineWorld {
                id: score
                implicitHeight: 408
                readonly property int field: 246
                readonly property var rival: machine.gauges.includes("cpu") ? machine.cpu : others[0] ?? lead
                readonly property var table: others.filter(reading => reading.label !== rival.label).concat(disks)

                PixelText {
                    x: 24
                    y: 12
                    text: score.machine.name
                }
                PixelText {
                    anchors.right: parent.right
                    anchors.rightMargin: 24
                    y: 12
                    text: score.asleep ? Lang.tr("forfeit") : score.machine.status
                }
                Repeater {
                    model: [score.lead, score.rival]
                    delegate: Column {
                        id: side
                        required property var modelData
                        required property int index
                        x: index * score.width / 2
                        y: 63
                        width: score.width / 2
                        spacing: 9
                        PixelText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            pixelSize: 9
                            color: score.asleep ? "#5a5a5a" : score.tone(side.modelData, "#d8d8d8")
                            text: score.asleep ? "0" : String(Math.round(side.modelData.ratio * 100))
                        }
                        PixelText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            color: "#8a8a8a"
                            text: side.modelData.label
                        }
                        KitLabel {
                            anchors.horizontalCenter: parent.horizontalCenter
                            font.pixelSize: 11
                            color: "#8a8a8a"
                            text: side.modelData.metric === "cpu" ? Lang.tr("of load") : side.modelData.summary
                        }
                    }
                }
                Column {
                    x: 24
                    y: score.field + 51
                    width: parent.width - 48
                    spacing: Math.max(0, Math.min(6, 105 / Math.max(1, score.table.length) - 24))
                    Repeater {
                        model: score.table
                        delegate: Item {
                            id: result
                            required property var modelData
                            width: parent?.width ?? 0
                            height: 24
                            KitLabel {
                                color: Style.text
                                font.weight: Font.Bold
                                text: result.modelData.label
                            }
                            KitLabel {
                                anchors.right: parent.right
                                color: score.tone(result.modelData, Style.text)
                                text: result.modelData.summary
                            }
                            Rail {
                                y: 17
                                width: parent.width
                                ratio: result.modelData.ratio
                                ink: score.tone(result.modelData, Style.text)
                            }
                        }
                    }
                }
            }
        }
    }

    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                const place = lit ? bounce(time * 1.1, 13) : 6;
                const height = lit ? bounce(time * 0.83 + 4, 14) : 8;
                for (let y = 0; y < 18; y += 3)
                    paintBlock(context, centre, y, 1, 2, over("#ffffff", 0.35));
                paintBlock(context, 1, Math.max(0, Math.min(12, height - 2)), 2, 6, "#ffffff");
                paintBlock(context, 19, Math.max(0, Math.min(12, lit ? height - 2 + Math.round(1.5 * Math.sin(time * 0.3)) : 6)), 2, 6, "#ffffff");
                paintBlock(context, 3 + place, height, 3, 3, "#ffffff");
            }
        }
    }

    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                const flash = time % 40 < 3;
                const face = flash ? "#000000" : "#ffffff";
                paintBlock(context, 3, 1, 17, 17, "#ffffff");
                paintBlock(context, 4, 2, 15, 15, face);
                engrave(context, flash ? "#ffffff" : "#000000");
            }
        }
    }

    Override {
        slot: "bar.world"

        BarWorld {
            readonly property int north: upper.top + 4
            readonly property int south: lower.bottom - 6

            onSettled: context => {
                for (let y = upper.top; y < lower.bottom; y += 6)
                    paintBlock(context, centre - 1, y, 2, 3, over("#ffffff", 0.3));
            }
            onDrawn: context => {
                const pace = 1.6;
                const field = south - north - 4;
                const ballAt = moment => ({ x: Math.round(bounce(moment * 0.93, columns - 4)), y: north + 3 + Math.round(bounce(moment * pace, field)) });
                const ball = ballAt(drift);
                for (let step = 1; step < 7; step++) {
                    const trail = ballAt(drift - step);
                    paintBlock(context, trail.x, trail.y, 3, 3, over("#ffffff", 0.5 - step * 0.07));
                }
                paintBlock(context, ball.x, ball.y, 3, 3, "#ffffff");
                const rising = Math.floor(drift * pace / field) % 2 === 1;
                const guard = (chasing, phase) => Math.max(0, Math.min(columns - 12, chasing ? ball.x - 5 : 10 + Math.round(8 * Math.sin(time * 0.06 + phase))));
                paintBlock(context, guard(rising, 0), north, 12, 3, "#ffffff");
                paintBlock(context, guard(!rising, 2), south, 12, 3, "#ffffff");
                const rally = Math.floor(drift * pace / field);
                const scores = [[Math.floor(rally / 5) % 10, upper.bottom - 14], [Math.floor(rally / 7) % 10, lower.top + 5]];
                for (const [score, y] of scores) {
                    PixelArt.digits[String(score)].forEach((row, line) => {
                        for (let column = 0; column < 3; column++) {
                            if (row[column] === "#")
                                paintBlock(context, 2 + column * 2, y + line * 2, 2, 2, over("#ffffff", 0.55));
                        }
                    });
                }
            }
        }
    }

    scene: PixelScene {
        property real played: 20
        readonly property int paddle: 7

        function ballAt(moment) {
            return Qt.point(5 + bounce(moment * 1.5, columns - 12), 1 + bounce(moment * 0.83, rows - 4));
        }

        function paintScore(context, ratio, x, ink) {
            const digits = PixelArt.compose(String(Math.round(ratio * 100)));
            paintSprite(context, digits, x - Math.floor(digits[0].length / 2), 2, { "#": ink }, ink);
        }

        function paintPaddle(context, x, near) {
            const ball = ballAt(played);
            const idle = rows / 2 + Math.sin(played * 0.08) * 6;
            const target = near ? ball.y : idle + (ball.y - idle) * 0.45;
            const y = asleep ? rows / 2 - 3 : Math.max(0, Math.min(rows - paddle, target - paddle / 2 + 1));
            paintBlock(context, x, y, 2, paddle, tint);
        }

        onAdvanced: played += asleep ? 0 : 0.6 + agitation * 2.4
        onDrawn: context => {
            for (let y = 0; y < rows; y += 4)
                paintBlock(context, 44, y, 2, 2, Style.track);
            if (!asleep) {
                paintScore(context, level, 28, blend(Style.card, Style.text, 0.45));
                paintScore(context, agitation, 62, blend(Style.card, Style.text, 0.45));
            }
            const ball = ballAt(played);
            paintPaddle(context, 2, ball.x < columns * 0.4);
            paintPaddle(context, columns - 4, ball.x > columns * 0.6);
            if (asleep) {
                paintSnore(context, 48, 10);
                return;
            }
            for (let trail = 3; trail >= 0; trail--) {
                const past = ballAt(played - trail * 1.2);
                paintBlock(context, past.x, past.y, 2, 2, blend(Style.card, tint, 1 - trail * 0.25));
            }
        }
    }

    Override {
        slot: "overview.realm"

        Tubes {
            game: "pong"
        }
    }
}
