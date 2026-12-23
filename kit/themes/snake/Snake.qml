import QtQuick
import qs.modules.kit.core
import qs.modules.kit.overview
import qs.modules.kit.crypto
import qs.modules.kit.machines

Theme {
    id: theme
    card: "#0d1208"
    accent: "#a4d13f"
    text: "#e9f2d8"
    focalHeight: 195

    readonly property color glass: "#a9bf4c"
    readonly property color pen: "#1f2b10"
    readonly property color pencil: "#3b4a20"
    readonly property color ember: "#bccf74"

    skin: Skin {
        plate: "#b4c95c"
        edge: theme.pen
        ink: theme.pen
        dim: theme.pencil
        glow: theme.pen
        alarm: "#9c1f1a"
        rise: "#1f6b2e"
        sky: theme.pen
        skyDim: theme.pencil
        skyShade: "transparent"
        border: 2
        clearing: 146
        words: ({
            music: Lang.tr("Ringtone"),
            day: Lang.tr("Battery"),
            tasks: Lang.tr("Reminders"),
            promethee: "Snake II",
            level: Lang.tr("Length"),
            apps: Lang.tr("Today's prey"),
            crypto: Lang.tr("24 h snake"),
            coins: Lang.tr("Tracked apples"),
            portfolio: Lang.tr("Pantry")
        })
    }

    component Blocks: Row {
        id: blocks
        required property real ratio
        property color ink: theme.pen
        readonly property int count: Math.max(1, Math.floor((width + 2) / 10))
        height: 8
        spacing: 2

        Repeater {
            model: blocks.count
            delegate: Rectangle {
                required property int index
                width: 8
                height: 8
                color: index + 0.5 < blocks.ratio * blocks.count || index === 0 && blocks.ratio > 0 ? blocks.ink : Qt.alpha(blocks.ink, 0.13)
            }
        }
    }

    Override {
        slot: "kit.meter"

        Blocks {}
    }

    Override {
        slot: "kit.plate"

        Rectangle {
            id: pane
            required property int place
            required property bool hot
            required property string title
            color: Style.skin.plate
            border.width: hot ? 4 : 2
            border.color: Style.skin.edge

            Repeater {
                model: 4
                delegate: Rectangle {
                    required property int index
                    x: index % 2 ? pane.width - 2 : 0
                    y: index > 1 ? pane.height - 2 : 0
                    width: 2
                    height: 2
                    color: theme.glass
                }
            }
        }
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: board
            readonly property bool charting: module === "crypto"
            readonly property bool dark: asleep && module === "machines"
            readonly property color pen: dark ? theme.ember : theme.pen
            readonly property int cell: vista ? 18 : module === "machines" ? 12 : 10
            readonly property int across: Math.max(8, Math.floor(width / cell))
            readonly property int down: Math.max(8, Math.floor(height / cell))
            readonly property real pitch: height / down
            readonly property var route: vista ? roam() : charting ? followPrice() : circleScreens()
            readonly property int body: charting ? route.length : Math.max(4, Math.round(vitals.level * (route.length - 12) * (vista ? 0.4 : 1)))
            readonly property int crawled: Math.floor(travel * 0.7)
            readonly property int head: charting ? route.length - 1 : asleep ? body : crawled % route.length
            readonly property int meal: (Math.floor(crawled / 23) * 23 + 26) % route.length
            readonly property int swallowed: Math.floor(crawled * 1.5) % (body + 18)

            function walk(spots, column, row) {
                const last = spots[spots.length - 1];
                let [x, y] = [last.x, last.y];
                while (x !== column || y !== row) {
                    if (x !== column)
                        x += Math.sign(column - x);
                    else
                        y += Math.sign(row - y);
                    spots.push({ x, y });
                }
            }

            function circleScreens() {
                const spots = [{ x: 0, y: 0 }];
                for (let station = 1; station < stations; station++) {
                    const wall = Math.round(station * across / stations);
                    walk(spots, wall - 1, 0);
                    walk(spots, wall - 1, down - 4);
                    walk(spots, wall, down - 4);
                    walk(spots, wall, 0);
                }
                walk(spots, across - 1, 0);
                walk(spots, across - 1, down - 1);
                walk(spots, 0, down - 1);
                walk(spots, 0, 1);
                return spots;
            }

            function roam() {
                const spots = [{ x: 1, y: 1 }];
                const right = across - 2;
                const lanes = 2 * Math.floor((down - 3) / 6) + 1;
                for (let lane = 0; lane <= lanes; lane++) {
                    const row = 1 + lane * 3;
                    walk(spots, lane % 2 ? 4 : right, row);
                    walk(spots, lane % 2 ? 4 : right, lane < lanes ? row + 3 : row);
                }
                walk(spots, 1, spots[spots.length - 1].y);
                walk(spots, 1, 2);
                return spots;
            }

            function followPrice() {
                const spots = [{ x: 1, y: rowAt(1) }];
                for (let column = 2; column < across - 4; column++)
                    walk(spots, column, rowAt(column));
                return spots;
            }

            function rowAt(column) {
                return Math.round(surfaceAt((column + 0.5) * cell) / pitch);
            }

            Rectangle {
                anchors.fill: parent
                color: board.dark ? "#39421f" : theme.glass
            }
            PixelScene {
                anchors.fill: parent
                still: true
                pixelSize: 1
                vitals: board.vitals
                cue: `${board.outline}:${board.dark}`
                onDrawn: context => {
                    const ink = Qt.alpha(board.pen, board.dark ? 0.05 : 0.045);
                    for (let row = 0; row < board.down; row++) {
                        for (let column = 0; column < board.across; column++)
                            paintBlock(context, column * board.cell + 1, row * board.pitch + 1, board.cell - 2, board.cell - 2, ink);
                    }
                }
            }

            Repeater {
                model: board.route
                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    readonly property int behind: board.wrap(board.head - index, board.route.length)
                    readonly property bool alive: behind < board.body
                    readonly property bool full: alive && behind > 0 && behind === board.swallowed && !board.asleep
                    readonly property int inset: full ? 0 : 1
                    visible: alive
                    x: modelData.x * board.cell + inset
                    y: Math.round(modelData.y * board.pitch) + inset
                    width: board.cell - inset * 2
                    height: width
                    color: board.pen

                    Rectangle {
                        visible: parent.behind === 0
                        anchors.centerIn: parent
                        width: 4
                        height: 4
                        color: board.dark ? "#39421f" : theme.glass
                    }
                }
            }

            Item {
                readonly property var spot: (board.charting ? { x: board.across - 3, y: board.route[board.head]?.y ?? 0 } : board.route[board.meal]) ?? { x: 0, y: 0 }
                visible: !board.asleep && board.beat % 10 < 8 && (board.charting || board.wrap(board.head - board.meal, board.route.length) >= board.body)
                x: spot.x * board.cell
                y: Math.round(spot.y * board.pitch)

                PixelSprite {
                    x: 1
                    pixelSize: 2
                    color: theme.pen
                    frames: [["..#.", ".##.", "####", "####", ".##."]]
                }
            }
        }
    }

    Override {
        slot: "crypto.popup"

        Panorama {
            id: market
            readonly property var headline: Crypto.splitPrice(Crypto.price)
            readonly property int inner: width - 48

            implicitWidth: 420
            implicitHeight: shelf.y + shelf.implicitHeight + 22
            vitals: Crypto.vitals
            module: "crypto"
            relief: Crypto.series.length > 1 ? Crypto.series.map(value => 0.05 + 0.8 * value) : [Crypto.vitals.level]

            function sign(label) {
                const change = Crypto.numeric(label);
                return change > 0 ? "▲" : change < 0 ? "▼" : "=";
            }

            PixelText {
                x: 24
                y: 14
                color: theme.pen
                text: Crypto.active?.name ?? Crypto.symbol
            }
            PixelText {
                anchors.right: parent.right
                anchors.rightMargin: 24
                y: 14
                color: theme.pencil
                text: Crypto.stale ? Lang.tr("Offline") : Style.skin.word("crypto", "")
            }
            Rectangle {
                x: 24
                y: 34
                width: market.inner
                height: 2
                color: theme.pen
            }
            Row {
                x: 24
                y: 46
                spacing: 8
                visible: !Crypto.loading

                PixelText {
                    pixelSize: 5
                    color: theme.pen
                    text: market.headline.value
                }
                PixelText {
                    y: 24
                    color: theme.pen
                    text: market.headline.unit
                }
            }
            Rectangle {
                anchors.right: parent.right
                anchors.rightMargin: 24
                y: 48
                visible: !Crypto.loading
                width: move.width + 14
                height: 32
                color: theme.pen

                PixelText {
                    id: move
                    x: 7
                    y: 6
                    pixelSize: 3
                    color: theme.glass
                    text: Crypto.percent.replace("\u2212", "-")
                }
            }

            Column {
                id: shelf
                x: 24
                y: 222
                width: market.inner
                spacing: 7

                Repeater {
                    model: Crypto.alerts
                    delegate: Rectangle {
                        id: warning
                        required property var modelData
                        width: shelf.width
                        height: 24
                        color: theme.pen

                        KitLabel {
                            x: 8
                            width: parent.width - 16
                            anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideRight
                            font.pixelSize: 12
                            font.weight: Font.Bold
                            color: theme.glass
                            text: `! ${warning.modelData.title}`
                        }
                    }
                }
                Item {
                    visible: Crypto.coins.length > 0
                    width: parent.width
                    height: 18

                    KitLabel {
                        font.pixelSize: 11
                        font.weight: Font.Bold
                        color: theme.pen
                        text: Style.skin.word("coins", "")
                    }
                    CryptoCells {
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        labels: Crypto.periods
                        tones: labels.map(() => theme.pencil)
                    }
                    Rectangle {
                        y: 17
                        width: parent.width
                        height: 2
                        color: theme.pen
                    }
                }
                Repeater {
                    model: Crypto.coins
                    delegate: Rectangle {
                        id: row
                        required property var modelData
                        readonly property color ink: modelData.active ? theme.glass : theme.pen
                        width: shelf.width
                        height: 24
                        color: modelData.active ? theme.pen : "transparent"

                        KitLabel {
                            x: 6
                            anchors.verticalCenter: parent.verticalCenter
                            font.weight: Font.Bold
                            color: row.ink
                            text: `${market.sign(row.modelData.change_24h)} ${row.modelData.symbol}`
                        }
                        CryptoSparkline {
                            x: 68
                            y: 3
                            width: 56
                            height: 18
                            series: row.modelData.series
                            stroke: row.ink
                            stepped: true
                        }
                        KitLabel {
                            anchors.right: changes.left
                            anchors.verticalCenter: parent.verticalCenter
                            font.weight: Font.Bold
                            color: row.ink
                            text: row.modelData.price
                        }
                        CryptoCells {
                            id: changes
                            anchors.right: parent.right
                            anchors.rightMargin: 6
                            anchors.verticalCenter: parent.verticalCenter
                            labels: [row.modelData.change_1h, row.modelData.change_24h, row.modelData.change_7d]
                            tones: labels.map(() => row.ink)
                        }
                    }
                }
                Item {
                    id: larder
                    readonly property var holdings: Crypto.portfolio
                    visible: holdings !== null
                    width: parent.width
                    height: stock.implicitHeight

                    Column {
                        id: stock
                        width: parent.width
                        spacing: 6

                        Rectangle {
                            width: parent.width
                            height: 2
                            color: theme.pen
                        }
                        Item {
                            width: parent.width
                            height: 18

                            PixelText {
                                color: theme.pen
                                text: larder.holdings?.total ?? ""
                            }
                            KitLabel {
                                anchors.right: parent.right
                                font.pixelSize: 12
                                color: theme.pen
                                text: `${larder.holdings?.change_24h ?? ""} ${larder.holdings?.change_24h_pct ?? ""}`
                            }
                        }
                        Repeater {
                            model: larder.holdings?.positions ?? []
                            delegate: Item {
                                id: holding
                                required property var modelData
                                width: stock.width
                                height: 17

                                KitLabel {
                                    font.weight: Font.Bold
                                    color: theme.pen
                                    text: holding.modelData.symbol
                                }
                                Blocks {
                                    x: 46
                                    y: 5
                                    width: parent.width - 206
                                    ratio: holding.modelData.share ?? 0
                                }
                                KitLabel {
                                    anchors.right: parent.right
                                    anchors.rightMargin: 78
                                    font.pixelSize: 12
                                    color: theme.pencil
                                    text: holding.modelData.quantity
                                }
                                KitLabel {
                                    anchors.right: parent.right
                                    font.pixelSize: 12
                                    color: theme.pen
                                    text: holding.modelData.value
                                }
                            }
                        }
                    }
                }
                Rectangle {
                    width: parent.width
                    height: 2
                    color: theme.pen
                }
                Item {
                    width: parent.width
                    height: 16

                    KitLabel {
                        font.pixelSize: 11
                        color: theme.pencil
                        text: Lang.tr("Wheel: next")
                    }
                    KitLabel {
                        anchors.right: parent.right
                        font.pixelSize: 11
                        font.weight: Font.Bold
                        color: theme.pen
                        text: Lang.tr("Right click: chart →")
                    }
                }
            }
        }
    }

    Override {
        slot: "machines.popup"

        MachineStage {
            radius: 10

            MachineWorld {
                id: nokia
                implicitHeight: 408
                readonly property color pen: asleep ? theme.ember : theme.pen

                Column {
                    x: 27
                    y: 27
                    width: parent.width - 54
                    spacing: 9

                    Item {
                        width: parent.width
                        height: 18

                        PixelText {
                            color: nokia.pen
                            text: nokia.machine.name
                        }
                        PixelText {
                            anchors.right: parent.right
                            color: nokia.pen
                            text: nokia.asleep ? "game over" : nokia.machine.status
                        }
                    }
                    Rectangle {
                        width: parent.width
                        height: 2
                        color: nokia.pen
                    }
                    Item {
                        width: parent.width
                        height: 66

                        PixelText {
                            id: score
                            pixelSize: 6
                            color: nokia.stormy && nokia.beat % 10 < 5 ? Qt.alpha(nokia.pen, 0.35) : nokia.pen
                            text: nokia.lead.headline.value
                        }
                        KitLabel {
                            x: score.width + 9
                            y: 28
                            font.weight: Font.Bold
                            color: nokia.pen
                            text: nokia.lead.headline.unit
                        }
                        KitLabel {
                            y: 49
                            color: nokia.pen
                            text: nokia.lead.caption ?? ""
                        }
                    }
                    Repeater {
                        id: lines
                        model: [...nokia.others, ...nokia.disks]
                        delegate: Item {
                            id: line
                            required property var modelData
                            width: parent.width
                            height: Math.max(28, Math.min(56, 238 / lines.count - 9))

                            KitLabel {
                                font.weight: Font.Bold
                                color: nokia.pen
                                text: line.modelData.label
                            }
                            Rectangle {
                                visible: line.modelData.warning
                                anchors.fill: summary
                                anchors.leftMargin: -6
                                anchors.rightMargin: -2
                                color: nokia.pen
                            }
                            KitLabel {
                                id: summary
                                anchors.right: parent.right
                                font.weight: Font.Bold
                                color: line.modelData.warning ? theme.glass : nokia.pen
                                text: `${line.modelData.warning ? "! " : ""}${line.modelData.summary}`
                            }
                            Blocks {
                                y: 20
                                width: parent.width
                                ratio: line.modelData.ratio
                                ink: nokia.pen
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
                const track = [];
                for (let step = 0; step < 5; step++)
                    track.push([step, 0]);
                for (let step = 0; step < 5; step++)
                    track.push([5, step]);
                for (let step = 5; step > 0; step--)
                    track.push([step, 5]);
                for (let step = 5; step > 0; step--)
                    track.push([0, step]);
                const head = lit ? Math.floor(time / 2) : 3;
                for (let step = 12; step >= 0; step--) {
                    const [x, y] = track[wrap(head - step, track.length)];
                    paintBlock(context, 2 + x * 3, y * 3, 3, 3, over("#1d2a10", step % 2 ? 0.78 : 1));
                }
                const [headX, headY] = track[wrap(head, track.length)];
                paintBlock(context, 3 + headX * 3, 1 + headY * 3, 1, 1, "#d3e88a");
                if (!lit || time % 8 < 6)
                    stamp(context, ["..g.", ".##.", "####", "####", ".##."], 9, 6, { "#": "#9c1f1a", "g": "#1d2a10" });
            }
        }
    }

    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                paintBlock(context, 11, 0, 1, 3, "#1d2a10");
                paintBlock(context, 12, 1, 4, 1, "#1d2a10");
                paintBlock(context, 13, 0, 3, 1, "#1d2a10");
                disc(context, 8, (distance, angle, x, y) => y > 7 && x === 0 || y < -6 && Math.abs(x) < 2 ? null : distance > 5.5 && angle > -2.7 && angle < -2 ? "#d3e88a" : "#1d2a10", centre, 10);
                engrave(context, "#c9e07f", centre, 10);
            }
        }
    }

    Override {
        slot: "bar.world"

        BarWorld {
            readonly property int cell: 3
            readonly property var trail: {
                const spots = [];
                const across = Math.floor(columns / cell);
                let left = true;
                for (let line = 1; line < Math.floor(rows / cell); line++) {
                    const y = line * cell;
                    const open = views.some(view => y > view.top + 1 && y < view.bottom - cell - 1);
                    const near = views.some(view => y > view.top - 12 && y < view.bottom + 8);
                    if (!near)
                        continue;
                    const edge = left ? 0 : across - 1;
                    spots.push([edge, line]);
                    if (open && line % 3 === 0) {
                        for (let step = 1; step < across; step++)
                            spots.push([left ? step : across - 1 - step, line]);
                        left = !left;
                    }
                }
                return spots;
            }

            onSettled: context => {
                for (const view of views) {
                    for (let y = view.top; y < view.bottom; y += cell) {
                        for (let x = 0; x < columns; x += cell)
                            paintBlock(context, x + 1, y + 1, 1, 1, over(pen, 0.14));
                    }
                }
            }
            onDrawn: context => {
                const length = 26 + Math.round(level * 34);
                const head = 70 + Math.floor(drift * 0.6);
                const ink = stormy ? "#7d1712" : pen;
                const meal = (Math.floor(head / 60) * 60 + 59) % trail.length;
                const [appleX, appleY] = trail[meal];
                if (time % 8 < 6) {
                    paintSprite(context, [".#.", "###", ".#."], appleX * cell, appleY * cell, { "#": "#9c1f1a" }, "#9c1f1a");
                }
                for (let step = 0; step < length; step++) {
                    const [x, y] = trail[wrap(head - step, trail.length)];
                    const [nextX, nextY] = trail[wrap(head - step - 1, trail.length)];
                    paintBlock(context, x * cell, y * cell, 2, 2, ink);
                    if (step < length - 1 && Math.abs(nextX - x) + Math.abs(nextY - y) === 1)
                        paintBlock(context, Math.min(x, nextX) * cell + (nextX === x ? 0 : 2), Math.min(y, nextY) * cell + (nextY === y ? 0 : 2), nextX === x ? 2 : 1, nextY === y ? 2 : 1, ink);
                }
                const [x, y] = trail[wrap(head, trail.length)];
                paintBlock(context, x * cell - 1, y * cell - 1, 4, 4, ink);
                paintBlock(context, x * cell + 1, y * cell, 1, 1, ground);
            }
        }
    }

    scene: PixelScene {
        property real crawled: 150
        readonly property int across: Math.floor(columns / 3)
        readonly property int down: 8
        readonly property int circuit: across * down
        readonly property int bodyLength: asleep ? 12 : 8 + Math.round(level * 110)

        function cellAt(position) {
            const place = wrap(position, circuit);
            const lap = across - 1;
            if (place >= lap * down)
                return Qt.point(0, down - 1 - (place - lap * down));
            const row = Math.floor(place / lap);
            const step = place % lap;
            return Qt.point(row % 2 ? lap - step : 1 + step, row);
        }

        function paintBody(context) {
            const head = Math.floor(crawled);
            for (let segment = bodyLength; segment >= 0; segment--) {
                const cell = cellAt(head - segment);
                const next = cellAt(head - segment + 1);
                const ink = segment === 0 ? Style.text : blend(Style.card, tint, 1 - segment / bodyLength * 0.65);
                const left = segment ? Math.min(cell.x, next.x) : cell.x;
                const top = segment ? Math.min(cell.y, next.y) : cell.y;
                const wide = segment && cell.x !== next.x ? 5 : 2;
                const tall = segment && cell.y !== next.y ? 5 : 2;
                paintBlock(context, left * 3, top * 3 + 1, wide, tall, ink);
            }
        }

        function paintApple(context) {
            const meal = Math.ceil(Math.floor(crawled + 1) / 37) * 37;
            const cell = cellAt(meal);
            paintBlock(context, cell.x * 3, cell.y * 3 + 1, 2, 2, time % 8 < 6 ? "#ff5f6d" : "#ffd0d4");
        }

        onAdvanced: crawled += asleep ? 0 : 0.3 + agitation * 2
        onDrawn: context => {
            for (let x = 0; x < across; x++) {
                for (let y = 0; y < down; y++)
                    paintPixels(context, x * 3, y * 3 + 1, 1, Style.track);
            }
            paintBody(context);
            if (asleep)
                paintSnore(context, 44, 12);
            else
                paintApple(context);
        }
    }

    Override {
        slot: "overview.realm"

        Tubes {
            game: "snake"
        }
    }
}
