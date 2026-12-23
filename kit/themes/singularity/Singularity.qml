import QtQuick
import qs.modules.kit.core
import qs.modules.kit.overview
import qs.modules.kit.themes.grok

Grok {
    id: theme
    card: "#0b0605"
    accent: "#ff9a4a"
    text: "#fff1e0"
    focalHeight: 92
    beam: "#ffb066"
    seam: "#4d2415"
    alert: "#ff4a3d"
    pallor: 0

    readonly property var blaze: ["#3a1008", "#8a2c10", "#d9601f", "#ff9a45", "#ffd29a", "#fff6e8"]
    crew: ({ "#": "#8a6a58", "w": "#fff1e0", "k": "#1c0d08", "g": "#ff9a45" })

    readonly property var vesselFrames: [
        [
            "....oo.oo....",
            "..oo..w..oo..",
            ".o....w....o.",
            ".o....w....o.",
            "o.....w.....o",
            "o....www....o",
            ".wwwwwkwwwww.",
            "o....www....o",
            "o.....w.....o",
            ".o....w....o.",
            ".o....w....o.",
            "..oo..w..oo..",
            "....oo.oo...."
        ],
        [
            "....ooooo....",
            "..o.......o..",
            ".ow.......wo.",
            "...w.....w...",
            "o...w...w...o",
            "o....www....o",
            "o....wkw....o",
            "o....www....o",
            "o...w...w...o",
            "...w.....w...",
            ".ow.......wo.",
            "..o.......o..",
            "....ooooo...."
        ]
    ]

    skin: Skin {
        frame: ["#fff1e0", "#ffa552", "#5a2a18"]
        plate: "#e00b0605"
        edge: "#5a2a18"
        ink: "#fff1e0"
        dim: "#c09a84"
        glow: "#ffa552"
        sky: "#fff6e8"
        skyDim: "#e8c4a4"
        skyShade: "#e0100503"
        words: ({
            locked: Lang.tr("Crew asleep"),
            gallery: Lang.tr("Observatory"),
            assistant: Lang.tr("Houston"),
            session: Lang.tr("Event horizon"),
            polkit: Lang.tr("Airlock"),
            music: Lang.tr("Gravitational waves"),
            day: Lang.tr("Dilated time"),
            tasks: Lang.tr("Trajectories"),
            promethee: Lang.tr("Horizon"),
            level: Lang.tr("Orbit"),
            apps: Lang.tr("Absorbed matter"),
            crypto: Lang.tr("Singularity"),
            coins: Lang.tr("Celestial bodies"),
            portfolio: Lang.tr("Total mass")
        })
    }

    Override {
        slot: "kit.wallpaper"

        World {
            id: frontier
            readonly property real shadow: Math.round(height * 0.17)
            readonly property real holeX: Math.round(width * 0.5)
            readonly property real holeY: Math.round(height * 0.45)

            BlackHole {
                anchors.fill: parent
                grain: 1
                girth: frontier.shadow
                centre: Qt.vector2d(frontier.holeX, frontier.holeY)
                phase: frontier.travel * 0.2 % 50000
                beat: frontier.beat % 50000
                heat: frontier.vitals.level
                ember: frontier.stormy ? 1 : 0
            }

            Repeater {
                model: 14
                delegate: Rectangle {
                    required property int index
                    readonly property real fall: frontier.wrap(frontier.travel * 0.004 + index / 14, 1)
                    readonly property real spin: fall * 6 + index * 2.4
                    readonly property real span: frontier.shadow * (1.5 + 3.4 * Math.pow(1 - fall, 0.8))
                    x: Math.round(frontier.holeX + Math.cos(spin) * span)
                    y: Math.round(frontier.holeY + Math.sin(spin) * span * 0.2 - Math.cos(spin) * span * 0.2)
                    visible: Math.sin(spin) > 0 || span > frontier.shadow * 2.6
                    width: index % 3 ? 1 : 2
                    height: 1
                    color: theme.blaze[2 + Math.min(3, Math.floor(fall * 4))]
                }
            }

            PixelSprite {
                readonly property real path: frontier.crossing(frontier.travel * 0.35 + frontier.width * 0.2, 60)
                pixelSize: 1
                interval: 900
                frames: theme.vesselFrames
                inks: ({ "o": "#d8c4b4", "w": "#fff6e8", "k": "#ff9a45" })
                x: Math.round(path)
                y: Math.round(frontier.height * 0.84 - path * 0.12)
            }

            PixelSprite {
                pixelSize: 2
                interval: 900
                frames: theme.astronautFrames
                inks: theme.crew
                x: Math.round(frontier.width * 0.14 + 14 * Math.sin(frontier.beat * 0.011))
                y: Math.round(frontier.height * 0.66 + 9 * Math.sin(frontier.beat * 0.017))
            }
        }
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: rift
            readonly property bool vast: module === "machines"
            readonly property real girth: vast ? 36 : subject === "sidebar" ? 34 : 25
            readonly property real holeX: vast ? width / 2 : width - (module === "crypto" ? 150 : subject === "clock" ? 84 : 104)
            horizon: vast ? 236 : module === "promethee" ? 190 : 176
            swing: vast ? 26 : module === "promethee" ? 24 : 70

            BlackHole {
                width: rift.width
                height: rift.height
                grain: 2
                girth: rift.girth
                centre: Qt.vector2d(rift.holeX, rift.vast ? 158 : subject === "sidebar" ? 100 : subject === "clock" ? 128 : 122)
                phase: rift.travel * 0.2 % 50000
                beat: rift.beat % 50000
                heat: rift.asleep ? 0 : rift.vitals.level
                ember: rift.stormy ? 1 : 0
            }

            PixelScene {
                anchors.fill: parent
                still: true
                vitals: rift.vitals
                cue: rift.outline
                onDrawn: context => {
                    const rocks = ["#7a2c12", "#4a1a0c", "#2e1009", "#1d0a06", "#120705"];
                    const surfaces = Array.from({ length: columns }, (unused, x) => Math.round(rift.surfaceAt(x * pixelSize) / pixelSize - 1.6 * Math.abs(Math.sin(x * 0.31)) - 1.2 * scatter(Math.floor(x / 3))));
                    surfaces.forEach((top, x) => {
                        const lit = Math.max(0.25, 1 - Math.abs(x * pixelSize - rift.holeX) / (rift.width * 0.75));
                        paintBlock(context, x, top, 1, rows - top, "#0b0605");
                        paintPixels(context, x, top, 1, blend("#5a2210", rift.stormy ? tint : "#ffd29a", lit));
                        for (let y = top + 1; y < Math.min(rows, top + 22); y++) {
                            const layer = Math.floor((y - top) / 4 + dither(x, y) * 1.3 + (1 - lit) * 1.5);
                            if (layer < rocks.length)
                                paintPixels(context, x, y, 1, rocks[layer]);
                        }
                    });
                }
            }

            PixelSprite {
                readonly property real path: rift.crossing(rift.travel * 1.1 + rift.width * 0.3, 60)
                pixelSize: 2
                interval: 700
                frames: theme.astronautFrames
                inks: theme.crew
                x: rift.snap(path, 2)
                y: rift.snap(rift.surfaceAt(path + 11) - 24 - 14 * Math.abs(Math.sin(path * 0.045)), 2)
            }
        }
    }

    Override {
        slot: "promethee.mark"

        BarMark {
            onDrawn: context => {
                const inks = theme.blaze.map(ink => blend(ground, ink, lit ? 1 : 0.75));
                const arc = front => {
                    for (const [reach, warmth] of [[11, 2], [10, 3], [9, 4], [8, 5]]) {
                        for (let step = 0; step < 72; step++) {
                            const angle = step / 72 * Math.PI * 2;
                            if (Math.sin(angle) >= 0 !== front)
                                continue;
                            const swirl = Math.sin(angle * 3 - time * 0.4 + reach) > 0.3 ? 1 : 0;
                            const bulge = front ? 0 : 5.4 * Math.exp(-Math.pow(Math.cos(angle) * reach / 6.5, 2));
                            paintPixels(context, centre + Math.round(reach * Math.cos(angle)), middle + Math.round(reach * 0.2 * Math.sin(angle) - Math.cos(angle) * 2.4 - bulge), 1, inks[Math.max(1, warmth - swirl)]);
                        }
                    }
                };
                disc(context, 7, (distance, angle) => distance > 6.2 ? inks[Math.sin(angle * 2 + time * 0.2) > 0 ? 3 : 2] : null);
                arc(false);
                disc(context, 5, distance => distance > 4.4 ? inks[5] : "#000000");
                arc(true);
            }
        }
    }

    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                const ring = front => {
                    for (const [reach, tone] of [[10.6, "#d9601f"], [9.4, "#ffd29a"]]) {
                        for (let step = 0; step < 80; step++) {
                            const angle = step / 80 * Math.PI * 2;
                            const gleam = wrap(angle - time * 0.14, Math.PI * 2) < 0.9;
                            if (Math.sin(angle) >= 0 === front)
                                paintPixels(context, centre + Math.round(reach * Math.cos(angle)), middle + 1 + Math.round(reach * 0.38 * Math.sin(angle) - Math.cos(angle) * 2.4), 1, gleam ? "#fff6e8" : front ? tone : over(tone, 0.6));
                        }
                    }
                };
                ring(false);
                disc(context, 7, (distance, angle, x, y) => distance > 6.4 ? "#fff1d6" : x + y > 5 + dither(x + 8, y + 8) * 4 ? "#d9601f" : "#ffa552", centre, middle - 1);
                engrave(context, "#2e1009", centre, middle - 1);
                ring(true);
            }
        }
    }

    Override {
        slot: "bar.world"

        BarWorld {
            id: shaft
            onSettled: context => sprinkle(context, 110, 11, over("#ffd29a", 0.4), "#fff6e8")
            onDrawn: context => {
                for (let index = 0; index < 10; index++) {
                    if (scatter(index + Math.floor(time / 7)) > 0.6)
                        paintPixels(context, Math.floor(scatter(index + 31) * columns), Math.floor(scatter(index + 91) * rows), 1, "#fff6e8");
                }
                const x = Math.round(centre - 5 + 7 * Math.sin(time * 0.03));
                const y = Math.round(upper.middle - 5 + Math.min(16, upper.height / 4) * Math.sin(time * 0.021));
                paintSprite(context, theme.astronautFrames[Math.floor(time / 9) % 2], x, y, theme.crew);
            }

            BlackHole {
                z: -1
                y: shaft.lower.top * shaft.pixelSize
                width: parent.width
                height: shaft.lower.height * shaft.pixelSize
                visible: height > 40
                grain: 2
                girth: Math.min(19, height / 9)
                lean: 1.12
                centre: Qt.vector2d(width / 2, height / 2)
                phase: shaft.drift * 0.12 % 50000
                beat: shaft.time % 50000
                heat: shaft.level
                ember: shaft.stormy ? 1 : 0
            }
        }
    }

    Override {
        slot: "overview.realm"

        Orbit {
            id: maelstrom
            tracers: ["#ffb066", "#ff7a2f", "#a8401a"]
            heart: Component {
                Vortex {
                    girth: 38 * maelstrom.unit
                    lift: maelstrom.eye
                }
            }
        }
    }
}
