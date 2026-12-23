import QtQuick
import qs.modules.kit.core
import qs.modules.kit.overview
import qs.modules.kit.machines

Theme {
    id: theme
    card: "#17131c"
    accent: "#4fd1ff"
    text: "#ececf0"
    focalHeight: 140

    readonly property var neons: ["#4fd1ff", "#ff7ad9", "#ffe14f", "#62d66b", "#ff9f43", "#b36bff"]
    readonly property color phosphor: "#7dff9a"
    readonly property color phosphorShade: "#0a3a1a"

    readonly property var discFrames: [
        [
            "###..#.#.###.",
            "#..#.#.#.#..#",
            "#..#.#.#.#..#",
            "#..#.#.#.#..#",
            "###...#..###."
        ]
    ]
    readonly property var platterFrames: [
        [
            "..#########..",
            "####.....####",
            "..#########.."
        ]
    ]

    skin: Skin {
        frame: theme.neons
        plate: "#2a2532"
        edge: "#554d60"
        ink: "#f2eef7"
        dim: "#b0a6bd"
        glow: "#7dff9a"
        sky: "#eafff0"
        skyDim: "#9fe0b0"
        skyShade: "#0a3a1a"
        radius: 4
        clearing: 232
        words: ({
            music: Lang.tr("Hi-fi stereo"),
            day: Lang.tr("Playback"),
            tasks: Lang.tr("To watch"),
            promethee: Lang.tr("▶ Play"),
            level: Lang.tr("Chapter"),
            apps: Lang.tr("Now showing"),
            crypto: Lang.tr("24 h channel"),
            coins: Lang.tr("Channel guide"),
            portfolio: Lang.tr("Video library")
        })
    }

    component Logo: Item {
        id: logo
        required property color ink
        property int unit: 6
        implicitWidth: 13 * unit
        implicitHeight: 9 * unit
        PixelSprite {
            pixelSize: logo.unit
            color: logo.ink
            frames: discFrames
        }
        PixelSprite {
            y: 6 * logo.unit
            pixelSize: logo.unit
            color: logo.ink
            frames: platterFrames
        }
    }

    Override {
        slot: "kit.wallpaper"

        World {
            id: screen
            readonly property int unit: 9
            readonly property int roomX: Math.max(1, width - 13 * unit)
            readonly property int roomY: Math.max(1, height - 9 * unit)
            readonly property real drift: travel * 5 + width * 0.3
            readonly property int hits: Math.floor(drift / roomX) + Math.floor(drift * 0.62 / roomY)
            readonly property color neon: stormy ? Style.alert : neons[hits % neons.length]

            Rectangle {
                anchors.fill: parent
                color: "#0a0c1c"
            }
            PixelScene {
                anchors.fill: parent
                still: true
                vitals: screen.vitals
                cue: `${screen.width}:${screen.neon}`
                onDrawn: context => {
                    const inks = [0.05, 0.1, 0.16].map(strength => blend("#0a0c1c", screen.neon, strength));
                    for (let y = 0; y < rows; y++) {
                        for (let x = 0; x < columns; x++) {
                            const far = Math.hypot((x - columns / 2) / columns, (y - rows / 2) / rows) * 2;
                            const shade = Math.floor((1.15 - far) * 3 + dither(x, y) - 0.5);
                            if (shade > 0)
                                paintPixels(context, x, y, 1, inks[Math.min(2, shade - 1)]);
                        }
                    }
                }
            }
            Repeater {
                model: 5
                delegate: Logo {
                    required property int index
                    readonly property real past: screen.drift - (4 - index) * 22
                    x: screen.snap(screen.bounce(past, screen.roomX))
                    y: screen.snap(screen.bounce(past * 0.62, screen.roomY))
                    unit: screen.unit
                    ink: Qt.alpha(screen.neon, index === 4 ? 1 : 0.05 + index * 0.05)
                }
            }
            Repeater {
                model: Math.ceil(screen.height / 6)
                delegate: Rectangle {
                    required property int index
                    y: index * 6
                    width: screen.width
                    height: 2
                    color: "#38000000"
                }
            }
            Rectangle {
                y: screen.beat * 4 % (screen.height + 160) - 80
                width: parent.width
                height: 60
                color: "#08ffffff"
            }
        }
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: room
            readonly property bool lounge: module === "machines"
            readonly property int margin: lounge ? 12 : 3
            readonly property int bezel: lounge ? 12 : 6
            readonly property int roof: lounge ? 45 : 3
            readonly property int chin: lounge ? 24 : 18
            readonly property int tall: lounge ? 252 : Style.skin.clearing + (module === "crypto" ? 14 : 0) - 9 - roof
            readonly property int glassTop: roof + bezel
            readonly property int glassTall: tall - bezel - chin
            readonly property int glassLeft: margin + bezel
            readonly property int ceiling: lounge ? 36 : 118
            readonly property int roomX: Math.max(1, width - 2 * glassLeft - logoSize * 13)
            readonly property int roomY: Math.max(1, glassTall - ceiling - logoSize * 9 - (lounge ? 60 : 6))
            readonly property int logoSize: lounge ? 6 : 4
            readonly property real drift: travel * 3 + width * 0.3
            readonly property int hits: Math.floor(drift / roomX) + Math.floor(drift * 0.45 / roomY)
            readonly property color neon: asleep ? Style.muted : stormy ? Style.alert : neons[hits % neons.length]
            readonly property int logoX: glassLeft + (asleep ? roomX / 2 : Math.round(bounce(drift, roomX)))
            readonly property int logoY: glassTop + ceiling + (asleep ? roomY / 2 : Math.round(bounce(drift * 0.45, roomY)))
            horizon: 158
            swing: 78

            PixelScene {
                anchors.fill: parent
                still: true
                vitals: room.vitals
                cue: room.outline
                onDrawn: context => {
                    const shelf = (room.roof + room.tall) / pixelSize;
                    const papers = ["#2b2036", "#33263f", "#3c2b46"];
                    for (let y = 0; y < shelf; y++) {
                        for (let x = 0; x < columns; x++) {
                            const petal = Math.abs((x + 6) % 12 - 6) + Math.abs(y % 12 - 6);
                            paintPixels(context, x, y, 1, papers[petal < 3 ? 2 : petal < 6 ? 1 : 0]);
                        }
                    }
                    const woods = ["#4a2f24", "#432a20", "#3a241c"];
                    for (let y = Math.floor(shelf); y < rows; y++) {
                        for (let x = 0; x < columns; x++) {
                            const grain = Math.sin(x * 0.045 + Math.sin(y * 0.7) * 1.6 + y * 0.9);
                            paintPixels(context, x, y, 1, woods[grain > 0.75 ? 2 : grain > 0 ? 1 : 0]);
                        }
                    }
                    paintBlock(context, 0, shelf, columns, 1, "#8a5a3e");
                    paintBlock(context, 0, shelf + 1, columns, 1, "#241510");
                }
            }

            Repeater {
                model: room.stations
                delegate: Rectangle {
                    id: television
                    required property int index
                    readonly property real offset: room.width / room.stations * index + room.margin
                    x: offset
                    y: room.roof
                    width: room.width / room.stations - room.margin * 2
                    height: room.tall
                    radius: room.lounge ? 18 : 12
                    color: "#2f2a35"
                    border.width: 3
                    border.color: "#4a4352"

                    Rectangle {
                        x: room.bezel
                        y: room.bezel
                        width: parent.width - room.bezel * 2
                        height: room.glassTall
                        radius: 9
                        color: "#0a0c1c"
                        clip: true

                        Logo {
                            x: room.logoX - television.offset - room.bezel
                            y: room.logoY - room.glassTop
                            unit: room.logoSize
                            ink: room.neon
                        }
                        PixelScene {
                            anchors.fill: parent
                            visible: room.module === "crypto"
                            still: true
                            vitals: room.vitals
                            cue: room.outline
                            onDrawn: context => {
                                for (let x = 0; x < columns; x++) {
                                    const crest = Math.round((room.surfaceAt(x * pixelSize + room.glassLeft) - room.glassTop) / pixelSize);
                                    for (let y = Math.max(0, crest); y < rows; y++) {
                                        if (y === crest || dither(x, y) < 0.7 - (y - crest) / 40)
                                            paintPixels(context, x, y, 1, Qt.alpha(phosphor, y === crest ? 0.8 : 0.28));
                                    }
                                }
                            }
                        }
                        Repeater {
                            model: Math.ceil(room.glassTall / 6)
                            delegate: Rectangle {
                                required property int index
                                y: index * 6
                                width: parent.width
                                height: 2
                                color: "#30000000"
                            }
                        }
                        Rectangle {
                            y: room.beat * 4 % (room.glassTall + 90) - 40
                            width: parent.width
                            height: 40
                            color: "#0cffffff"
                        }
                    }
                    KitLabel {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.verticalCenter: parent.bottom
                        anchors.verticalCenterOffset: -room.chin / 2
                        font.pixelSize: room.lounge ? 11 : 9
                        color: "#a79eb2"
                        text: "P I X E L T R O N"
                    }
                    Rectangle {
                        anchors.right: parent.right
                        anchors.rightMargin: 18
                        anchors.verticalCenter: parent.bottom
                        anchors.verticalCenterOffset: -room.chin / 2
                        width: 6
                        height: 6
                        color: room.asleep ? Style.alert : "#62d66b"
                    }
                }
            }

            PixelSprite {
                readonly property int span: Math.max(1, room.width - 72)
                readonly property real walked: room.travel * 1.4 + 90
                visible: room.lounge
                pixelSize: 3
                color: "#0d0a10"
                inks: ({ "e": room.asleep ? "#0d0a10" : "#ffe14f" })
                frames: room.asleep ? PixelArt.sleepingCat : PixelArt.cat
                mirrored: Math.floor(walked / span) % 2 !== 0
                x: 18 + room.snap(room.bounce(walked, span))
                y: room.roof - implicitHeight - (room.asleep ? 0 : room.snap(6 * Math.abs(Math.sin(walked * 0.12))))
            }
        }
    }

    Override {
        slot: "kit.plate"

        Rectangle {
            id: recorder
            required property int place
            required property bool hot
            required property string title
            radius: 4
            color: Style.skin.plate
            border.width: 2
            border.color: hot ? Style.alert : Style.skin.edge

            Rectangle {
                x: 3
                y: 2
                width: parent.width - 6
                height: 2
                color: "#7b7188"
            }
            Repeater {
                model: 2
                delegate: Rectangle {
                    required property int index
                    x: index === 0 ? 12 : recorder.width - 30
                    y: recorder.height
                    width: 18
                    height: 4
                    color: "#0d0a10"
                }
            }
        }
    }

    Override {
        slot: "kit.meter"

        Item {
            id: needle
            required property real ratio
            required property color ink
            readonly property int count: Math.max(1, Math.floor(width / 6))

            Repeater {
                model: needle.count
                delegate: Rectangle {
                    required property int index
                    readonly property bool lit: index < Math.round(needle.ratio * needle.count) || index === 0 && needle.ratio > 0
                    x: index * 6
                    y: needle.height - height
                    width: 4
                    height: Math.round(4 + (needle.height - 4) * index / needle.count)
                    color: lit ? needle.ink : "#4a4155"
                }
            }
        }
    }

    Override {
        slot: "machines.popup"

        MachineStage {
            radius: 14

            MachineWorld {
                id: lounge
                implicitHeight: 474

                Item {
                    x: 24
                    y: 57
                    width: parent.width - 48
                    height: 216

                    PixelScene {
                        anchors.fill: parent
                        visible: lounge.asleep
                        still: !lounge.asleep
                        interval: 120
                        vitals: lounge.vitals
                        onDrawn: context => {
                            const greys = ["#15151a", "#2c2c34", "#55555f", "#8a8a96"];
                            for (let y = 0; y < rows; y++) {
                                for (let x = 0; x < columns; x += 2)
                                    paintPixels(context, x, y, 2, greys[Math.floor(Math.random() * 3.3)]);
                            }
                            paintBlock(context, 0, 0, columns, 11, "#15151a");
                            paintBlock(context, columns / 2 - 30, rows / 2 - 7, 60, 14, "#15151a");
                        }
                    }
                    PixelText {
                        anchors.centerIn: parent
                        visible: lounge.asleep
                        pixelSize: 2
                        text: Lang.tr("NO SIGNAL")
                    }
                    PixelText {
                        x: 12
                        y: 10
                        color: phosphor
                        shade: phosphorShade
                        text: `${lounge.asleep ? "■" : "▶"} ${lounge.machine.name}`
                    }
                    PixelText {
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        y: 10
                        color: phosphor
                        shade: phosphorShade
                        text: lounge.machine.status
                    }
                    PixelText {
                        id: figure
                        visible: !lounge.asleep
                        x: 12
                        y: parent.height - 51
                        pixelSize: 5
                        color: lounge.tone(lounge.lead, "#eafff0")
                        shade: phosphorShade
                        text: lounge.lead.headline.value
                    }
                    KitLabel {
                        visible: figure.visible
                        anchors.left: figure.right
                        anchors.leftMargin: 9
                        y: parent.height - 46
                        font.pixelSize: 12
                        font.weight: Font.Bold
                        color: phosphor
                        text: `${lounge.lead.headline.unit}\n${lounge.lead.caption}`
                    }
                }

                Row {
                    x: 12
                    y: 312
                    spacing: 9
                    Repeater {
                        model: lounge.others
                        delegate: Plate {
                            id: volume
                            required property var modelData
                            required property int index
                            width: (lounge.width - 24 - 9 * (lounge.others.length - 1)) / Math.max(1, lounge.others.length)
                            height: 48
                            place: index
                            hot: modelData.warning
                            Item {
                                width: parent.width
                                height: 13
                                KitLabel {
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                    text: volume.modelData.label
                                }
                                KitLabel {
                                    anchors.right: parent.right
                                    font.pixelSize: 11
                                    color: lounge.tone(volume.modelData, Style.skin.dim)
                                    text: volume.modelData.figures.join(" / ")
                                }
                            }
                            Meter {
                                width: parent.width
                                ratio: volume.modelData.ratio
                                ink: lounge.tone(volume.modelData, phosphor)
                            }
                        }
                    }
                }

                Column {
                    x: 12
                    y: 369
                    spacing: 6
                    Repeater {
                        model: lounge.disks.slice(0, 3)
                        delegate: Item {
                            id: deck
                            required property var modelData
                            required property int index
                            readonly property color ink: lounge.asleep ? Style.muted : neons[index]
                            width: lounge.width - 24
                            height: 27
                            Slot {
                                anchors.fill: parent
                                name: "kit.plate"
                                given: ({ place: deck.index, hot: deck.modelData.warning, title: "" })
                            }
                            Rectangle {
                                x: 9
                                y: 8
                                width: 12
                                height: 12
                                radius: 6
                                color: deck.ink
                                Rectangle {
                                    anchors.centerIn: parent
                                    width: 4
                                    height: 4
                                    radius: 2
                                    color: Style.skin.plate
                                }
                            }
                            KitLabel {
                                x: 28
                                width: 62
                                anchors.verticalCenter: parent.verticalCenter
                                elide: Text.ElideRight
                                font.pixelSize: 11
                                font.weight: Font.Bold
                                text: deck.modelData.label
                            }
                            Meter {
                                x: 94
                                y: 9
                                width: 80
                                ratio: deck.modelData.ratio
                                ink: lounge.tone(deck.modelData, deck.ink)
                            }
                            Rectangle {
                                anchors.right: parent.right
                                anchors.rightMargin: 6
                                y: 5
                                width: 96
                                height: 18
                                color: "#0d0a10"
                                KitLabel {
                                    anchors.centerIn: parent
                                    font.pixelSize: 11
                                    color: lounge.tone(deck.modelData, "#5effc0")
                                    text: deck.modelData.summary
                                }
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
                paintBlock(context, 6, 0, 1, 1, "#8d8796");
                paintBlock(context, 7, 1, 1, 1, "#8d8796");
                paintBlock(context, 8, 2, 1, 1, "#8d8796");
                paintBlock(context, 15, 0, 1, 1, "#8d8796");
                paintBlock(context, 14, 1, 1, 1, "#8d8796");
                paintBlock(context, 13, 2, 1, 1, "#8d8796");
                paintBlock(context, 2, 3, 19, 13, "#5a4a3a");
                paintBlock(context, 2, 3, 19, 1, "#7d684f");
                paintBlock(context, 3, 4, 13, 11, "#15121a");
                paintBlock(context, 4, 16, 3, 2, "#3b3026");
                paintBlock(context, 16, 16, 3, 2, "#3b3026");
                paintBlock(context, 17, 5, 3, 2, "#c9bfae");
                paintBlock(context, 17, 8, 3, 2, "#c9bfae");
                paintBlock(context, 18, 12, 1, 1, lit && time % 10 < 6 ? "#ff4658" : "#5a2028");
                if (lit) {
                    const ink = neons[Math.floor(time / 12) % neons.length];
                    for (let line = 0; line < 7; line++)
                        paintBlock(context, 7, 6 + line, 1 + (line < 4 ? line : 6 - line) * 2, 1, ink);
                    paintBlock(context, 3, 4 + Math.floor(time / 2) % 11, 13, 1, over("#ffffff", 0.35));
                } else {
                    paintBlock(context, 7, 9, 5, 1, "#4d4658");
                }
            }
        }
    }

    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                disc(context, 9, (distance, angle) => {
                    if (distance > 8.4)
                        return "#8f8a99";
                    const sweep = wrap(angle + time * 0.12, Math.PI) / Math.PI * neons.length;
                    const gleam = over(neons[Math.floor(sweep)], 0.8);
                    return distance > 6 ? gleam : "#1c1822";
                });
                engrave(context, "#ffffff");
            }
        }
    }

    Override {
        slot: "bar.world"

        BarWorld {
            onSettled: context => {
                for (let y = 0; y < rows; y += 2)
                    paintPixels(context, 0, y, columns, over("#000000", 0.28));
            }
            onDrawn: context => {
                const speed = 0.38;
                const right = columns - 26;
                const floor = upper.height - 14;
                const x = Math.round(bounce(drift * speed * 0.7, right));
                const y = upper.top + 2 + Math.round(bounce(drift * speed, floor));
                const hits = Math.floor(drift * speed * 0.7 / right) + Math.floor(drift * speed / floor);
                const ink = neons[hits % neons.length];
                discFrames[0].forEach((row, line) => {
                    for (let column = 0; column < row.length; column++) {
                        if (row[column] === "#")
                            paintBlock(context, x + column * 2, y + line * 2, 2, 2, ink);
                    }
                });
                paintBlock(context, x + 4, y + 11, 18, 1, ink);
                paintBlock(context, x, y + 12, 26, 1, ink);
                for (let bar = 0; bar < 8; bar++) {
                    const beat = Math.abs(Math.sin(time * (0.12 + bar * 0.021) + bar * 1.7));
                    const tall = Math.round((0.25 + 0.75 * beat) * (lower.height - 6) / 4);
                    for (let step = 0; step < tall; step++)
                        paintBlock(context, bar * 4 + 1, lower.bottom - 3 - step * 4, 3, 3, step === tall - 1 ? "#ffffff" : neons[Math.min(5, Math.floor(step * 4 / lower.height * 7) + 2) % 6]);
                }
            }
        }
    }

    scene: PixelScene {
        property real drifted: 14
        readonly property int players: asleep ? 1 : 1 + Math.round(level * 3)

        function paintPlayer(context, index) {
            const logo = discFrames[0];
            const roomX = columns - logo[0].length;
            const roomY = rows - logo.length - 2;
            const path = drifted + index * 47;
            const x = asleep ? roomX / 2 : bounce(path, roomX);
            const y = asleep ? roomY / 2 : bounce(path * 0.61 + index * 9, roomY);
            const hits = Math.floor(path / roomX) + Math.floor((path * 0.61 + index * 9) / roomY);
            const ink = asleep || stormy ? tint : neons[(hits + index * 2) % neons.length];
            paintSprite(context, logo, Math.round(x), Math.round(y), { "#": ink }, ink);
            paintBlock(context, x + 1, y + 6, 11, 1, ink);
        }

        onAdvanced: drifted += asleep ? 0 : 0.35 + agitation * 2
        onDrawn: context => {
            for (let index = players - 1; index >= 0; index--)
                paintPlayer(context, index);
            if (asleep)
                paintSnore(context, 54, 5);
        }
    }

    Override {
        slot: "overview.realm"

        Tubes {
            game: "dvd"
        }
    }
}
