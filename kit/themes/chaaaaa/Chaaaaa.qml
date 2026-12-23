import QtQuick
import qs.modules.common
import qs.modules.kit.core
import qs.modules.kit.machines
import qs.modules.kit.overview
import qs.modules.kit.promethee
import qs.services
import "chatto.js" as Chatto

Theme {
    id: theme
    card: "#fff8ee"
    accent: "#ff6200"
    text: "#151515"
    focalHeight: 172
    pixelated: false
    positive: dusk ? "#17a67c" : "#0b7a55"
    alert: "#e5365b"
    family: Appearance.font.family.main

    readonly property var coats: ({
        orange: "#ff8a3d",
        purple: "#a885ff",
        blue: "#5aa9ff",
        green: "#3fd0a8",
        pink: "#ff86b8",
        yellow: "#ffc933"
    })

    readonly property bool dusk: DateTime.clock.hours >= 21 || DateTime.clock.hours < 7

    skin: Skin {
        plate: "#f7ffffff"
        edge: "transparent"
        ink: theme.text
        dim: "#6d6660"
        glow: "#e05300"
        sky: theme.dusk ? "#ffffff" : "#16264d"
        skyDim: theme.dusk ? "#cfd3ff" : "#2c477f"
        skyShade: theme.dusk ? "#99070b2a" : "#b3ffffff"
        border: 0
        radius: 16
        gap: 12
        words: ({
            music: Lang.tr("Purr"),
            day: Lang.tr("My day"),
            tasks: Lang.tr("To do (or not)"),
            promethee: "Chaaaaa",
            level: Lang.tr("Purring"),
            apps: Lang.tr("Today's cats"),
            crypto: Lang.tr("24 h stroll"),
            coins: Lang.tr("Herd"),
            portfolio: Lang.tr("Kibble")
        })
    }

    component Ear: Rectangle {
        width: 13
        height: 13
        radius: 3
        rotation: 45
    }

    component Bubble: Rectangle {
        id: bubble
        required property var reading
        property bool featured: false
        implicitWidth: words.implicitWidth + (featured ? 28 : 14)
        implicitHeight: words.implicitHeight + (featured ? 14 : 8)
        radius: featured ? 18 : 10
        color: reading.warning ? "#ffe3e8" : "#f7ffffff"

        Rectangle {
            visible: bubble.featured
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.bottom
            width: 12
            height: 12
            radius: 3
            rotation: 45
            color: bubble.color
        }
        Column {
            id: words
            anchors.centerIn: parent
            spacing: 0

            KitLabel {
                anchors.horizontalCenter: parent.horizontalCenter
                font.pixelSize: bubble.featured ? 27 : 11
                font.weight: Font.Bold
                color: bubble.reading.warning ? Style.alert : Style.text
                text: bubble.featured ? `${bubble.reading.headline.value} ${bubble.reading.headline.unit}` : bubble.reading.label
            }
            KitLabel {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: text !== ""
                font.pixelSize: bubble.featured ? 12 : 10
                color: Style.muted
                text: bubble.featured ? bubble.reading.caption ?? "" : bubble.reading.summary
            }
        }
    }

    Override {
        slot: "kit.meter"

        Rectangle {
            id: thread
            required property real ratio
            required property color ink
            radius: height / 2
            color: Qt.alpha(ink, 0.18)

            Rectangle {
                width: puff.x + puff.width / 2
                height: parent.height
                radius: parent.radius
                color: thread.ink
            }
            Item {
                id: puff
                x: Math.round(thread.ratio * (thread.width - width))
                anchors.verticalCenter: parent.verticalCenter
                width: 15
                height: 13

                Repeater {
                    model: [0, 8]
                    delegate: Ear {
                        required property int modelData
                        x: modelData
                        y: -1
                        width: 7
                        height: 7
                        radius: 1
                        color: Qt.darker(thread.ink, 1.15)
                    }
                }
                Rectangle {
                    anchors.fill: parent
                    radius: 7
                    color: Qt.lighter(thread.ink, 1.12)
                }
                Repeater {
                    model: [4, 9]
                    delegate: Rectangle {
                        required property int modelData
                        x: modelData
                        y: 5
                        width: 2
                        height: 3
                        color: "#1c1210"
                    }
                }
            }
        }
    }

    Override {
        slot: "kit.plate"

        Item {
            id: cushion
            required property int place
            required property bool hot
            required property string title
            readonly property color fur: hot ? Style.alert : Object.values(theme.coats)[place % 6]

            Repeater {
                model: [16, 36]
                delegate: Ear {
                    required property int modelData
                    x: modelData
                    y: -4
                    color: cushion.fur
                }
            }
            Rectangle {
                anchors.fill: parent
                radius: Style.skin.radius
                color: cushion.hot ? "#ffe3e8" : Style.skin.plate
            }
        }
    }

    Override {
        slot: "kit.wallpaper"

        Valley {
            property var relief
        }
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: country

            Valley {
                anchors.fill: parent
                vitals: country.vitals
                world: country
            }
        }
    }

    Override {
        slot: "machines.popup"

        MachineStage {
            radius: 22

            MachineWorld {
                id: pasture
                implicitWidth: 312
                implicitHeight: 372

                Row {
                    x: 12
                    y: 12
                    spacing: 7

                    Rectangle {
                        width: title.implicitWidth + 24
                        height: 26
                        radius: 13
                        color: Style.text

                        KitLabel {
                            id: title
                            anchors.centerIn: parent
                            font.weight: Font.Bold
                            color: "#ffffff"
                            text: pasture.machine.name
                        }
                    }
                    Rectangle {
                        visible: state.text !== ""
                        width: state.implicitWidth + 18
                        height: 26
                        radius: 13
                        color: "#d9ffffff"

                        KitLabel {
                            id: state
                            anchors.centerIn: parent
                            font.pixelSize: 12
                            font.weight: Font.Medium
                            text: pasture.asleep ? Lang.tr("Chatto is napping") : pasture.machine.status
                        }
                    }
                }

                Repeater {
                    model: pasture.asleep ? 3 : 0
                    delegate: PixelText {
                        required property int index
                        readonly property real drift: (pasture.beat / 40 + index / 3) % 1
                        x: 214 + Math.round(drift * 26)
                        y: 204 - Math.round(drift * 54)
                        opacity: Math.min(1, 4 * drift, 4 * (1 - drift))
                        pixelSize: 2
                        color: "#4a3fb0"
                        text: "Z"
                    }
                }
                Bubble {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: Chatto.crownOf(pasture.vitals.level) - height - 12
                    featured: true
                    reading: pasture.lead
                }
                Repeater {
                    model: pasture.others.slice(0, 2)
                    delegate: Bubble {
                        required property var modelData
                        required property int index
                        x: index ? 8 : pasture.width - width - 8
                        y: 160
                        reading: modelData
                    }
                }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: parent.height - height - 10
                    spacing: 6

                    Repeater {
                        model: pasture.disks.slice(0, 3)
                        delegate: Bubble {
                            required property var modelData
                            reading: modelData
                        }
                    }
                }
            }
        }
    }

    Override {
        slot: "promethee.badge"

        Item {
            implicitWidth: Style.vertical ? Appearance.sizes.verticalBarWidth : nap.implicitWidth
            implicitHeight: nap.implicitHeight

            Grid {
                id: nap
                anchors.centerIn: parent
                columns: Style.vertical ? 1 : 2
                spacing: Style.dressed ? 4 : Style.vertical ? 1 : 7
                horizontalItemAlignment: Grid.AlignHCenter
                verticalItemAlignment: Grid.AlignVCenter

                PixelSprite {
                    readonly property var ears: ["..##......##..", ".####....####.", ".############.", ".############.", "##############"]
                    readonly property var chin: ["##############", "##############", ".############.", "...########..."]
                    color: Promethee.available ? coats.orange : Style.muted
                    interval: 900
                    frames: Promethee.running
                        ? [[...ears, "###..####..###", "##.##.##.##.##", ...chin], [...ears, "##############", "##...####...##", ...chin]]
                        : [[...ears, "##############", "##...####...##", ...chin]]
                }
                KitLabel {
                    font.pixelSize: Style.dressed ? 15 : 12
                    font.weight: Font.Bold
                    color: Style.dressed ? Style.skin.ink : coats.orange
                    text: Style.vertical ? Promethee.formatCompact(Promethee.session ? Promethee.elapsed : Promethee.todaySeconds) : Promethee.summary
                }
            }
        }
    }

    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                const nod = time % 50 < 4 ? 1 : 0;
                stamp(context, [
                    ".#.........#.",
                    "###.......###",
                    "#p##.....##p#",
                    "#pp##...##pp#",
                    "#ppp#####ppp#",
                    "#############"
                ], 5, nod, { "#": "#e07a16", "p": "#ffb3c7" });
                disc(context, 7, (distance, angle, x, y) => distance > 6.4 ? "#e07a16" : x + y < -6 ? "#ffe9a8" : "#ffc247", centre, 10);
                engrave(context, "#7a3a00", centre, 10);
            }
        }
    }

    Override {
        slot: "bar.world"

        BarWorld {
            id: roof
            pixelSize: 2
            onSettled: context => {
                const inks = theme.dusk ? ["#0d1440", "#1d2766", "#3a3f8f", "#6d5bab"] : ["#69b8fb", "#9bd2ff", "#cfe9ff", "#fff0d8"];
                for (const view of views) {
                    for (let y = view.top; y < view.bottom; y++) {
                        const share = (y - view.top) / view.height * 4;
                        for (let x = 0; x < columns; x++)
                            paintPixels(context, x, y, 1, inks[Math.max(0, Math.min(3, Math.floor(share - 0.5 + dither(x, y & 3))))]);
                    }
                    for (let index = 0; index < 14; index++)
                        paintPixels(context, Math.floor(scatter(index + view.top) * columns), view.top + Math.floor(scatter(index + 50) * view.height * 0.7), 1, theme.dusk ? "#ffffff" : "#e8f6ff");
                    for (let x = 0; x < columns; x++) {
                        const blade = 4 + Math.floor(scatter(x + view.top) * 4);
                        paintBlock(context, x, view.bottom - blade, 1, blade, theme.dusk ? (x % 3 ? "#1f6b52" : "#2c8a68") : (x % 3 ? "#5cc26a" : "#86dc7c"));
                    }
                }
            }

            Repeater {
                model: [
                    { view: 0, x: 16, lift: 3, breadth: 27, coat: "orange", mood: "happy" },
                    { view: 1, x: 17, lift: 40, breadth: 18, coat: "blue", mood: "curious", wear: "beret" },
                    { view: 1, x: 15, lift: 22, breadth: 23, coat: "pink", mood: "happy", wear: "shades" },
                    { view: 1, x: 16, lift: 3, breadth: 28, coat: "purple", mood: "happy" }
                ]
                delegate: Canvas {
                    id: chatto
                    required property var modelData
                    required property int index
                    readonly property var view: roof.views[modelData.view]
                    readonly property real hop: Math.max(0, Math.sin(roof.time * 0.13 + index * 1.4))
                    readonly property bool blinking: (roof.time + index * 13) % 46 < 3
                    visible: modelData.lift + modelData.breadth < view.height + 8
                    width: 72
                    height: 76
                    x: modelData.x * 2 - 36
                    y: (view.bottom - modelData.lift) * 2 - 64 - Math.round(hop * 3) * 2
                    antialiasing: false
                    smooth: false
                    onBlinkingChanged: requestPaint()
                    onPaint: {
                        const context = getContext("2d");
                        context.reset();
                        Chatto.paint(context, 2, { x: 18, base: 32, breadth: modelData.breadth, coat: modelData.coat, wear: modelData.wear, mood: blinking ? "asleep" : modelData.mood, twitch: 0 });
                    }
                }
            }
        }
    }

    Override {
        slot: "overview.realm"

        Quest {
            seed: 29
            lakes: 0.95
            deep: "#5aa9ff"
            water: "#8cc7ff"
            foam: "#ffffff"
            shore: "#ffe9bd"
            land: "#bfe8a6"
            grove: "#a9dc93"
            hill: "#d6f3bd"
            trail: "#fff3dc"
            plank: "#ff6200"
            podium: "#ffc933"
            flora: [{ art: Flora.tree, inks: { "h": "#ffd0e4", "g": "#ff9cc6", "G": "#e06fa3", "t": "#8a5a3e" } }, { art: Flora.tree, inks: { "h": "#ffe08a", "g": "#ffc933", "G": "#e09f1a", "t": "#8a5a3e" } }, { art: Flora.tree, inks: { "h": "#a6ecd4", "g": "#3fd0a8", "G": "#25a383", "t": "#8a5a3e" } }, { art: Flora.bloom, inks: { "g": "#a885ff", "y": "#ffffff", "s": "#4fae6d" } }]
            landmarks: [{ art: Flora.fish, inks: { "o": "#5aa9ff", "e": "#ffffff", "k": "#151515" }, many: 5 }, { art: Flora.yarn, inks: { "r": "#ff86b8", "w": "#ffc4dc" }, many: 5 }]
            hero: Flora.cat
            heroInks: ({ "#": "#ff8a3d", "e": "#ffffff", "k": "#151515", "o": "#ff86b8", "w": "#fff3dc" })
            heroColor: "#ff8a3d"
            heroFlipped: true
            heroSize: 6
        }
    }

    scene: Valley {}
}
