import QtQuick
import qs.modules.kit.core
import qs.modules.kit.machines
import qs.modules.kit.themes.pandemonium

Theme {
    id: theme
    card: "#0a0406"
    accent: "#ff5a2a"
    text: "#f6e6cf"
    alert: "#ff3b6b"
    focalHeight: 150
    bar: BarLayout {
        form: "horizon"
    }

    property bool possessed: false
    property var blaze: ["#080306", "#2a0a10", "#7a1418", "#d8401c", "#ffb338", "#fff3c8"]
    property string vacancy: Lang.tr("VACANT")
    property var walkerInks: ({ "s": "#1c0a10", "k": "#080306", "o": blaze[4], "h": blaze[2] })
    property var flyerInks: ({ "h": blaze[2], "w": blaze[1], "o": blaze[5], "t": blaze[3] })

    property var walkerFrames: [
        [
            "...sss..",
            "..sssss.",
            "..skoko.",
            "..sssss.",
            "...sss..",
            "..sssss.",
            ".ssshsss",
            ".sssssss",
            "..sssss.",
            "..ss.ss.",
            ".ss...s."
        ],
        [
            "...sss..",
            "..sssss.",
            "..skoko.",
            "..sssss.",
            "...sss..",
            "..sssss.",
            ".ssshsss",
            ".sssssss",
            "..sssss.",
            "...sss..",
            "...s.s.."
        ]
    ]
    property var flyerFrames: [
        [
            "w...........w",
            "ww..h...h..ww",
            ".ww.h...h.ww.",
            ".wwwhhhhhwww.",
            "..wwhohohww..",
            "...whhhhhw...",
            ".....hhh.....",
            "....hhhhh..t.",
            ".....h.h.tt..",
            ".....h.htt..."
        ],
        [
            ".............",
            "....h...h....",
            "....h...h....",
            "....hhhhh....",
            "..wwhohohww..",
            ".wwwhhhhhwww.",
            "ww.w.hhh.w.ww",
            "w...hhhhh...w",
            ".....h.htt...",
            ".....h.h..t.."
        ]
    ]
    property var visage: [
        "h.............h",
        "hh...........hh",
        ".hh.........hh.",
        ".hhh.......hhh.",
        "..hhhsssssshh..",
        "...ssssssssss..",
        "...sesssssses..",
        "...seessssees..",
        "...sseesseess..",
        "....ssssssss...",
        ".....smmmms....",
        "......ssss.....",
        ".......ss......"
    ]
    property var guise: ({ "h": blaze[4], "s": blaze[2], "e": blaze[5], "m": blaze[4] })

    skin: Skin {
        frame: [theme.blaze[5], theme.blaze[4], theme.blaze[3], theme.blaze[2]]
        plate: "#e60a0406"
        edge: "#5c1a1a"
        ink: "#f6e6cf"
        dim: "#bf9a86"
        glow: "#ffb338"
        sky: "#fff3c8"
        skyDim: "#e8bd92"
        skyShade: "#e6080306"
        dusk: "#b3080306"
        words: ({
            locked: Lang.tr("The gates are shut"),
            gallery: Lang.tr("Circles of Hell"),
            assistant: Lang.tr("Familiar"),
            session: Lang.tr("Abandon all hope"),
            polkit: Lang.tr("Sign the pact"),
            music: Lang.tr("Choir of the damned"),
            day: Lang.tr("Eternity"),
            tasks: Lang.tr("Sins to expiate"),
            promethee: Lang.tr("Stolen fire"),
            level: Lang.tr("Circle"),
            apps: Lang.tr("Temptations"),
            crypto: Lang.tr("Mammon"),
            coins: Lang.tr("Cursed gold"),
            portfolio: Lang.tr("Price of a soul")
        })
    }
    prompt: TerminalPrompt {
        edge: "flames"
        linked: true
        glyph: "♆"
        trouble: "☠"
        inks: [theme.blaze[3], theme.blaze[4]]
    }

    Override {
        slot: "kit.wallpaper"

        World {
            id: dominion
            readonly property real shore: height * 0.76
            horizon: height * 0.95
            swing: height * 0.09

            Inferno {
                anchors.fill: parent
                blaze: theme.blaze
                grain: 2
                beat: dominion.beat
                travel: dominion.travel
                shore: dominion.shore
                heat: dominion.vitals.level
            }
            Idol {
                width: parent.width
                height: dominion.shore
                blaze: theme.blaze
                grain: 2
                beat: dominion.beat
                girth: dominion.height * 0.235
                centre: Qt.point(dominion.width / 2, dominion.height * 0.5)
                gaze: Qt.point(0.75 * Math.sin(dominion.beat * 0.013), 0.3 * Math.sin(dominion.beat * 0.007))
                possessed: theme.possessed
                waking: dominion.beat % 113 < 3 ? 0 : 1
                fury: dominion.stormy ? 1 : 0.25 + dominion.vitals.agitation * 0.75
                roar: 0.15 + dominion.vitals.agitation * 0.85
            }
            Citadel {
                anchors.fill: parent
                blaze: theme.blaze
                shore: dominion.shore
                levelAt: dominion.levelAt
                outline: dominion.outline
                stature: dominion.height * 0.36
                clearance: dominion.width * 0.3
                gates: [dominion.width * 0.15, dominion.width * 0.85]
                possessed: theme.possessed
            }
            Flock {
                anchors.fill: parent
                world: dominion
                frames: theme.flyerFrames
                inks: theme.flyerInks
                count: 4
                ceiling: dominion.height * 0.12
                depth: dominion.height * 0.4
            }
            Ledge {
                anchors.fill: parent
                pixelSize: 2
                blaze: theme.blaze
                world: dominion
            }
            Procession {
                world: dominion
                frames: theme.walkerFrames
                inks: theme.walkerInks
                chain: theme.blaze[3]
                count: 7
            }
        }
    }

    Override {
        slot: "kit.backdrop"

        World {
            id: shoreline
            readonly property bool crowded: module === "machines"
            readonly property real quay: crowded ? 176 : module === "promethee" ? 172 : 158
            readonly property real throne: width - ({ crypto: 164, music: 58 }[module] ?? 88)
            readonly property real girth: module === "promethee" ? 42 : 33
            horizon: crowded ? 262 : module === "promethee" ? 208 : 192
            swing: crowded ? 14 : 22

            Inferno {
                width: parent.width
                height: 330
                blaze: theme.blaze
                grain: 2
                beat: shoreline.beat
                travel: shoreline.travel
                shore: shoreline.quay
                hearth: shoreline.crowded ? width / 2 : shoreline.throne
                heat: shoreline.asleep || shoreline.crowded ? 0 : shoreline.vitals.level
            }
            Idol {
                visible: !shoreline.crowded && !shoreline.vista
                width: parent.width
                height: shoreline.quay
                blaze: theme.blaze
                grain: 2
                beat: shoreline.beat
                girth: shoreline.girth
                centre: Qt.point(shoreline.throne, shoreline.quay - shoreline.girth)
                gaze: Qt.point(-0.35 + 0.5 * Math.sin(shoreline.beat * 0.017), 0)
                possessed: theme.possessed
                waking: shoreline.asleep || shoreline.beat % 97 < 3 ? 0 : 1
                fury: shoreline.stormy ? 1 : shoreline.vitals.agitation
                roar: shoreline.asleep ? 0 : 0.15 + shoreline.vitals.agitation * 0.85
            }
            Citadel {
                width: parent.width
                height: shoreline.quay
                blaze: theme.blaze
                shore: shoreline.quay
                throne: shoreline.crowded ? width / 2 : shoreline.throne
                clearance: shoreline.crowded ? 20 : 110
                stature: 62
                levelAt: shoreline.levelAt
                outline: shoreline.outline
                possessed: theme.possessed
            }
            Ledge {
                anchors.fill: parent
                pixelSize: 2
                blaze: theme.blaze
                world: shoreline
            }
            Procession {
                visible: !shoreline.crowded
                world: shoreline
                frames: theme.walkerFrames
                inks: theme.walkerInks
                chain: theme.blaze[3]
                count: 4
            }
        }
    }

    Override {
        slot: "machines.popup"

        MachineStage {
            radius: 0

            MachineWorld {
                id: circle
                readonly property int rim: 252
                implicitHeight: rim + 10 + ledger.implicitHeight + 12

                Pit {
                    width: parent.width
                    height: circle.rim
                    blaze: theme.blaze
                    vitals: circle.vitals
                    readings: circle.readings
                    beat: circle.beat + circle.place * 31
                    gaze: Qt.point((circle.place % 2 ? -0.5 : 0.5) * Math.sin(circle.beat * 0.02 + circle.place), 0)
                    possessed: theme.possessed
                }

                PixelText {
                    x: 15
                    y: 15
                    text: circle.machine.name
                    color: Style.skin.sky
                    shade: Style.skin.skyShade
                }
                PixelText {
                    anchors.right: parent.right
                    anchors.rightMargin: 15
                    y: 15
                    text: circle.machine.status
                    color: Style.skin.skyDim
                    shade: Style.skin.skyShade
                }

                Plate {
                    id: ledger
                    x: 12
                    y: circle.rim + 10
                    width: parent.width - 24
                    hot: circle.stormy

                    Repeater {
                        model: circle.readings
                        delegate: Item {
                            id: entry
                            required property var modelData
                            required property int index
                            width: parent?.width ?? 0
                            height: 18

                            PixelText {
                                anchors.verticalCenter: parent.verticalCenter
                                pixelSize: 1
                                text: ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX"][entry.index] ?? ""
                                color: Style.skin.dim
                            }
                            KitLabel {
                                anchors.verticalCenter: parent.verticalCenter
                                x: 24
                                width: 68
                                elide: Text.ElideMiddle
                                font.pixelSize: 12
                                color: Style.skin.ink
                                text: entry.modelData.label
                            }
                            Meter {
                                x: 96
                                y: 4
                                width: parent.width - 200
                                ratio: entry.modelData.ratio
                                ink: circle.tone(entry.modelData, theme.blaze[3])
                            }
                            KitLabel {
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.right: parent.right
                                font.pixelSize: 12
                                color: circle.tone(entry.modelData, Style.skin.sky)
                                text: entry.modelData.summary
                            }
                        }
                    }
                }
            }
        }
    }

    Override {
        slot: "kit.plate"

        Rectangle {
            id: slab
            required property int place
            required property bool hot
            required property string title
            readonly property color trim: hot ? Style.alert : theme.blaze[4]
            color: Style.skin.plate
            border.width: 1
            border.color: hot ? Style.alert : Style.skin.edge

            Repeater {
                model: 2
                delegate: PixelSprite {
                    required property int index
                    x: index ? slab.width - width + 2 : -2
                    y: -6
                    pixelSize: 2
                    mirrored: index === 1
                    frames: [["#....", "##...", ".##..", ".####", "..###"]]
                    color: slab.trim
                    highlight: slab.trim
                }
            }
        }
    }

    Override {
        slot: "kit.meter"

        PixelScene {
            id: channel
            required property real ratio
            required property color ink
            implicitHeight: 9
            pixelSize: 1
            interval: 140
            vitals: ({ awake: true, asleep: false, stormy: false, level: ratio, agitation: 0 })
            cue: String(ink)
            onDrawn: context => {
                paintBlock(context, 0, 1, columns, 7, theme.blaze[1]);
                paintBlock(context, 0, 1, columns, 1, theme.blaze[0]);
                const filled = Math.round(columns * ratio);
                if (filled < 1)
                    return;
                paintBlock(context, 0, 2, filled, 5, channel.ink);
                for (let x = 0; x < filled; x++) {
                    const swell = Math.sin(x * 0.21 - time * 0.5) + Math.sin(x * 0.083 + time * 0.23);
                    if (swell > 0.5)
                        paintPixels(context, x, swell > 1.2 ? 4 : 3, 1, blend(channel.ink, theme.blaze[4], 0.8));
                }
                paintBlock(context, Math.max(0, filled - 3), 1, Math.min(3, filled), 7, theme.blaze[4]);
                paintBlock(context, Math.max(0, filled - 1), 1, 1, 7, theme.blaze[5]);
            }
        }
    }

    Override {
        slot: "notices.emblem"

        Possession {
            blaze: theme.blaze
        }
    }

    Override {
        slot: "indicators.scene"

        Candles {
            blaze: theme.blaze
        }
    }

    Override {
        slot: "lock.scene"

        Vigil {
            blaze: theme.blaze
            possessed: theme.possessed
        }
    }

    Override {
        slot: "session.stage"

        Summoning {
            blaze: theme.blaze
            possessed: theme.possessed
        }
    }

    Override {
        slot: "overview.realm"

        Oubliette {
            blaze: theme.blaze
            possessed: theme.possessed
            vacancy: theme.vacancy
        }
    }

    Override {
        slot: "bar.world"

        Shaft {
            blaze: theme.blaze
            possessed: theme.possessed
            flyerFrames: theme.flyerFrames
            flyerInks: theme.flyerInks
        }
    }

    scene: Hearthfire {
        blaze: theme.blaze
        visage: theme.visage
        guise: theme.guise
    }
}
