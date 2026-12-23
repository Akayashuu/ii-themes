import QtQuick
import qs.modules.kit.core
import qs.modules.kit.overview
import qs.modules.kit.machines

Theme {
    id: theme
    card: "#0c0c14"
    accent: "#b36bff"
    text: "#ebe9f5"
    focalHeight: 190

    readonly property var inks: ["#4fd8f0", "#f5d547", "#b36bff", "#62d66b", "#ff5f6d", "#5b7cff", "#ff9f43"]
    readonly property var pieces: [
        [[0, 0], [1, 0], [2, 0], [3, 0]],
        [[0, 0], [1, 0], [0, 1], [1, 1]],
        [[1, 0], [0, 1], [1, 1], [2, 1]],
        [[1, 0], [2, 0], [0, 1], [1, 1]],
        [[0, 0], [1, 0], [1, 1], [2, 1]],
        [[0, 0], [0, 1], [1, 1], [2, 1]],
        [[2, 0], [0, 1], [1, 1], [2, 1]]
    ]

    skin: Skin {
        frame: theme.inks
        plate: "#14141f"
        edge: "#5a5480"
        ink: theme.text
        dim: "#a7a3c4"
        glow: "#f5d547"
        sky: "#ffffff"
        skyDim: "#b9b5d6"
        skyShade: Qt.alpha("#000000", 0.8)
        border: 3
        words: ({
            music: "Korobeiniki",
            day: Lang.tr("The game"),
            tasks: Lang.tr("Pieces to place"),
            promethee: "Tetris",
            level: "Level",
            apps: Lang.tr("Today's lines"),
            crypto: Lang.tr("24 h score"),
            coins: Lang.tr("Tracked pieces"),
            portfolio: "Hi-score"
        })
    }

    component Block: Item {
        property color ink
        property int cell: 15
        width: cell
        height: cell

        Rectangle {
            width: parent.width - 1
            height: parent.height - 1
            color: Qt.darker(parent.ink, 1.7)
        }
        Rectangle {
            width: parent.width - 4
            height: parent.height - 4
            color: parent.ink
        }
        Rectangle {
            width: parent.width - 4
            height: parent.cell > 10 ? 3 : 2
            color: Qt.lighter(parent.ink, 1.35)
        }
    }

    component Piece: Item {
        id: piece
        required property int kind
        property color ink: theme.inks[kind]

        Repeater {
            model: theme.pieces[piece.kind]
            delegate: Block {
                required property var modelData
                x: modelData[0] * cell
                y: modelData[1] * cell
                ink: piece.ink
            }
        }
    }

    component Frame: Rectangle {
        property color rim: "#5a5480"
        color: "#14141f"
        border.width: 3
        border.color: rim

        Rectangle {
            x: 3
            y: 3
            width: parent.width - 6
            height: 1
            color: Qt.lighter(parent.rim, 1.5)
        }
        Rectangle {
            y: parent.height - 1
            width: parent.width
            height: 1
            color: Qt.darker(parent.rim, 2)
        }
    }

    component Panel: Frame {
        id: panel
        property string title
        property string figure
        property string shortFigure: figure
        property real ratio: 0
        property bool hot: false
        property color ink: Style.accent
        readonly property int count: Math.floor((width - 18) / 9)
        rim: hot ? Style.alert : "#5a5480"

        KitLabel {
            x: 10
            y: 7
            width: parent.width - amount.width - 24
            elide: Text.ElideRight
            font.pixelSize: 11
            color: "#a7a3c4"
            text: panel.title
        }
        KitLabel {
            id: amount
            x: panel.width - width - 10
            y: 6
            font.pixelSize: panel.width > 200 ? 13 : 11
            font.weight: Font.Bold
            color: panel.hot ? Style.alert : Style.text
            text: panel.width > 200 ? panel.figure : panel.shortFigure
        }
        Row {
            x: 10
            y: panel.height - 18

            Repeater {
                model: Math.max(0, panel.count)
                delegate: Block {
                    required property int index
                    cell: 9
                    opacity: index + 0.5 < panel.ratio * panel.count || index === 0 && panel.ratio > 0 ? 1 : 0.16
                    ink: panel.hot ? Style.alert : panel.ink
                }
            }
        }
    }

    Override {
        slot: "kit.meter"

        Row {
            id: meter
            required property real ratio
            required property color ink
            readonly property int count: Math.max(1, Math.floor(width / 9))

            Repeater {
                model: meter.count
                delegate: Block {
                    required property int index
                    cell: 9
                    opacity: index + 0.5 < meter.ratio * meter.count || index === 0 && meter.ratio > 0 ? 1 : 0.16
                    ink: theme.inks[Math.floor(index / 4) % 7]
                }
            }
        }
    }

    Override {
        slot: "kit.plate"

        Frame {
            required property int place
            required property bool hot
            required property string title
            rim: hot ? Style.alert : "#5a5480"
        }
    }

    Override {
        slot: "kit.tile"

        Item {
            id: brick
            property int place
            property bool lit
            property bool hovered
            property bool pressed
            readonly property color ink: Qt.tint(theme.inks[(place * 3 + 1) % 7], Qt.alpha(Style.card, lit ? 0 : hovered ? 0.62 : 0.74))

            Rectangle {
                anchors.fill: parent
                color: Qt.darker(brick.ink, 1.7)
            }
            Rectangle {
                width: parent.width - 3
                height: parent.height - 3
                color: Qt.lighter(brick.ink, brick.pressed ? 1 : 1.5)
            }
            Rectangle {
                x: 3
                y: 3
                width: parent.width - 6
                height: parent.height - 6
                color: brick.ink
            }
        }
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: well
            readonly property int cell: 15
            readonly property int across: Math.ceil(width / cell)
            readonly property int down: Math.ceil(height / cell)
            readonly property real hoist: height - down * cell
            readonly property int journey: Math.round(horizon / cell) + 9
            readonly property bool labelled: subject === "sidebar"
            readonly property int margin: labelled ? 11 : 0
            readonly property int lanes: labelled ? 1 : Math.max(1, Math.floor(across / 11))
            readonly property var skyline: Array.from({ length: across }, (unused, column) => crestAt(column))

            function crestAt(column) {
                const uneven = module === "crypto" ? 0 : Math.floor(pile.scatter(Math.floor(column / 2) + 3) * 3) - 1;
                return Math.round((surfaceAt((column + 0.5) * cell) - hoist) / cell) + uneven;
            }

            function kindOf(lane, turn) {
                return Math.floor(pile.scatter(turn * 5 + lane * 17 + 5) * 7);
            }

            PixelScene {
                id: pile
                anchors.fill: parent
                still: true
                vitals: well.vitals
                cue: well.outline
                onDrawn: context => {
                    context.translate(0, well.hoist);
                    for (let column = 0; column < well.across; column++) {
                        for (let row = 0; row < well.down; row++) {
                            if (row < well.skyline[column]) {
                                paintPixels(context, column * 5 + 2, row * 5 + 2, 1, "#232234");
                                continue;
                            }
                            const kind = Math.floor(scatter(Math.floor(column / 2) * 13 + Math.floor((row + column % 2) / 2)) * 7);
                            const depth = Math.min(0.62, (row - well.skyline[column]) * 0.045);
                            const ink = blend(faded(stormy ? tint : theme.inks[kind]), Style.card, depth);
                            paintBlock(context, column * 5, row * 5, 5, 5, blend(Style.card, ink, 0.5));
                            paintBlock(context, column * 5, row * 5, 4, 4, ink);
                            paintBlock(context, column * 5, row * 5, 4, 1, blend(ink, "#ffffff", 0.4));
                        }
                    }
                }
            }

            Repeater {
                model: well.asleep ? 0 : well.lanes
                delegate: Piece {
                    required property int index
                    readonly property int fallen: Math.floor(well.travel * 0.45) + index * 8
                    readonly property int turn: Math.floor(fallen / well.journey)
                    readonly property int step: fallen % well.journey
                    readonly property int column: well.margin + index * 11 + Math.floor(pile.scatter(turn * 7 + index * 31 + 60) * 8)
                    readonly property int landing: Math.min(...theme.pieces[kind].map(([x, y]) => (well.skyline[column + x] ?? well.down) - 1 - y))
                    readonly property bool landed: step - 2 > landing
                    kind: well.kindOf(index, turn)
                    x: column * well.cell
                    y: well.hoist + Math.min(landing, step - 2) * well.cell
                    opacity: landed && well.beat % 4 < 2 ? 0.45 : 1
                }
            }

            Repeater {
                model: well.module === "crypto" ? 0 : well.stations
                delegate: Frame {
                    id: next
                    required property int index
                    readonly property int lane: Math.min(well.lanes - 1, Math.floor((index + 0.5) * well.lanes / well.stations))
                    readonly property int kind: well.kindOf(lane, Math.floor((Math.floor(well.travel * 0.45) + lane * 8) / well.journey) + 1)
                    x: (index + 1) * well.width / well.stations - width - 12
                    y: well.labelled ? 56 : 38
                    width: 84
                    height: 52

                    KitLabel {
                        x: 8
                        y: 4
                        font.pixelSize: 9
                        color: "#a7a3c4"
                        text: "NEXT"
                    }
                    Piece {
                        x: (parent.width - (kind === 0 ? 60 : kind === 1 ? 30 : 45)) / 2
                        y: kind === 0 ? 23 : 17
                        kind: next.kind
                        ink: well.asleep ? Style.muted : theme.inks[kind]
                    }
                }
            }
        }
    }

    Override {
        slot: "machines.popup"

        MachineStage {
            radius: 8

            MachineWorld {
                id: board
                implicitWidth: 330
                implicitHeight: 420
                readonly property var panels: [...others, ...disks]
                readonly property int lines: Math.max(1, Math.ceil(panels.length / 2))

                PixelText {
                    x: 15
                    y: 12
                    shade: Style.skin.skyShade
                    text: board.machine.name
                }
                PixelText {
                    anchors.right: parent.right
                    anchors.rightMargin: 15
                    y: 12
                    color: Style.skin.glow
                    shade: Style.skin.skyShade
                    text: board.asleep ? "pause" : board.machine.status
                }

                PixelText {
                    x: 15
                    y: 38
                    pixelSize: 5
                    color: board.tone(board.lead, "#f5d547")
                    shade: Style.skin.skyShade
                    text: board.lead.headline.value
                }
                KitLabel {
                    x: 15
                    y: 82
                    font.weight: Font.Bold
                    style: Text.Outline
                    styleColor: Style.card
                    text: `${board.lead.headline.unit} ${board.lead.caption}`.trim()
                }

                Grid {
                    id: panels
                    x: 15
                    y: parent.height - height - 15
                    width: parent.width - 30
                    columns: 2
                    spacing: 6

                    Repeater {
                        model: board.panels
                        delegate: Panel {
                            required property var modelData
                            required property int index
                            width: (panels.width - 6) / 2
                            height: Math.min(48, 168 / board.lines - 6)
                            title: modelData.label
                            figure: modelData.summary
                            shortFigure: modelData.figures.join("/")
                            ratio: modelData.ratio
                            hot: modelData.warning
                            ink: theme.inks[index % 7]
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
                const shapes = [
                    ["###", ".#."],
                    [".#", "##", ".#"],
                    [".#.", "###"],
                    ["#.", "##", "#."]
                ];
                const turned = lit ? Math.floor(time / 7) : 0;
                const shape = shapes[turned % 4];
                const ink = lit ? inks[Math.floor(turned / 4) % inks.length] : "#7a7492";
                const offsetX = Math.round(centre - shape[0].length * 2.5);
                const offsetY = Math.round(middle - shape.length * 2.5);
                shape.forEach((row, line) => {
                    for (let column = 0; column < row.length; column++) {
                        if (row[column] !== "#")
                            continue;
                        const x = offsetX + column * 5;
                        const y = offsetY + line * 5;
                        paintBlock(context, x, y, 5, 5, blend(ink, "#000000", 0.4));
                        paintBlock(context, x, y, 4, 4, blend(ink, "#ffffff", 0.45));
                        paintBlock(context, x + 1, y + 1, 3, 3, ink);
                    }
                });
            }
        }
    }

    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                for (let line = 0; line < 3; line++) {
                    for (let column = 0; column < 3; column++) {
                        const lively = (column + line * 3 + Math.floor(time / 5)) % 14 === 0;
                        const x = 2 + column * 6;
                        const y = line * 6;
                        paintBlock(context, x, y, 6, 6, "#a8851a");
                        paintBlock(context, x, y, 5, 5, "#fff2a8");
                        paintBlock(context, x + 1, y + 1, 4, 4, lively ? "#fff2a8" : "#f5d547");
                    }
                }
                engrave(context, "#3a2600", centre, 9);
            }
        }
    }

    Override {
        slot: "bar.world"

        BarWorld {
            readonly property int cell: 4
            readonly property int floor: Math.floor(lower.bottom / cell)
            readonly property int heap: Math.max(3, Math.round(level * (lower.height / cell - 5)))

            function brick(context, column, line, ink) {
                paintBlock(context, column * cell, line * cell, cell, cell, Qt.darker(ink, 1.9));
                paintBlock(context, column * cell, line * cell, cell - 1, cell - 1, ink);
                paintBlock(context, column * cell, line * cell, cell - 1, 1, Qt.lighter(ink, 1.35));
            }

            onSettled: context => {
                for (const view of views) {
                    for (let y = Math.ceil(view.top / cell); y < view.bottom / cell; y++) {
                        for (let x = 0; x < 8; x++)
                            paintBlock(context, x * cell + 3, y * cell + 3, 1, 1, over("#8f88c0", 0.35));
                    }
                }
                for (let line = 0; line < heap; line++) {
                    const hole = Math.floor(scatter(line + 3) * 8);
                    for (let column = 0; column < 8; column++) {
                        const crest = line >= heap - 2 && scatter(column * 5 + line) > 0.55;
                        if (column !== hole && !crest)
                            brick(context, column, floor - 1 - line, inks[Math.floor(scatter(Math.floor(column / 2) * 3 + Math.floor(line / 2) * 11) * 7)]);
                    }
                }
            }
            onDrawn: context => {
                const start = Math.floor(upper.top / cell) - 3;
                const landing = floor - heap - 1;
                const course = landing - start;
                for (let slot = 0; slot < 3; slot++) {
                    const moment = Math.floor(drift * 0.35) + Math.round(slot * course / 3);
                    const turn = Math.floor(moment / course);
                    const kind = Math.floor(scatter(turn * 3 + slot) * 7);
                    const lane = Math.floor(scatter(turn * 7 + slot * 5) * 5);
                    const line = start + moment % course;
                    const wobble = Math.min(5, Math.max(0, lane + Math.round(Math.sin(moment * 0.25))));
                    for (const [x, y] of pieces[kind])
                        brick(context, Math.min(7, wobble + x), line + y - 1, inks[kind]);
                }
            }
        }
    }

    scene: PixelScene {
        property real fallen: 0
        readonly property int across: Math.floor(columns / 3)
        readonly property int down: Math.floor(rows / 3)

        function stackAt(column) {
            const uneven = scatter(Math.floor(column / 2) + 3) * 2.4 - 1.2;
            return Math.max(0, Math.min(down - 2, Math.round(level * (down - 2) + uneven)));
        }

        function paintCell(context, column, row, ink) {
            const tone = faded(stormy ? tint : ink);
            paintBlock(context, column * 3, row * 3 + 2, 3, 3, blend(Style.card, tone, 0.55));
            paintBlock(context, column * 3, row * 3 + 2, 2, 2, tone);
        }

        function paintFalling(context, slot) {
            const journey = down + 2;
            const path = fallen + slot * 4;
            const round = Math.floor(path / journey) * 7 + slot * 31;
            const piece = Math.floor(scatter(round) * pieces.length);
            const column = Math.floor(slot * across / 3 + scatter(round + 11) * (across / 3 - 4));
            const landing = Math.min(...pieces[piece].map(([x, y]) => down - 1 - stackAt(column + x) - y));
            const row = Math.min(landing, Math.floor(path % journey) - 1);
            pieces[piece].forEach(([x, y]) => {
                if (row + y >= 0)
                    paintCell(context, column + x, row + y, inks[piece]);
            });
        }

        onAdvanced: fallen += 0.1 + agitation * 0.8
        onDrawn: context => {
            for (let column = 0; column < across; column++) {
                for (let row = 0; row < down; row++) {
                    if (row >= down - stackAt(column))
                        paintCell(context, column, row, inks[Math.floor(scatter(Math.floor(column / 2) * 13 + Math.floor((row + column % 2) / 2)) * inks.length)]);
                    else
                        paintPixels(context, column * 3 + 1, row * 3 + 3, 1, Style.track);
                }
            }
            if (asleep)
                paintSnore(context, 42, 5);
            else
                [0, 1, 2].forEach(slot => paintFalling(context, slot));
        }
    }

    Override {
        slot: "overview.realm"

        Tubes {
            game: "tetris"
        }
    }
}
