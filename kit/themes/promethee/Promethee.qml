import QtQuick
import qs.modules.kit.core
import qs.modules.kit.overview

Theme {
    card: "#262626"
    accent: "#df633a"
    text: "#f2f2f2"
    prompt: TerminalPrompt {
        edge: "pills"
        glyph: "▲"
    }
    inset: "#303030"
    band: "#202020"
    track: "#3d3d3d"
    muted: "#9a9a9a"
    neutral: "#a8a8a8"
    faint: "#6b6b6b"
    alert: "#ff6470"

    readonly property var climberFrames: [
        ["..ff....", ".fyyf...", "..yy.hh.", "..t..hh.", "..t.bbb.", "..bbbbb.", "....bbb.", "....bbb.", "....b.b.", "...bb.b."],
        [".ff.....", ".fyyf...", "..yy.hh.", "..t..hh.", "..t.bbb.", "..bbbbb.", "....bbb.", "....bbb.", "....b.b.", "....b.bb"]
    ]

    Override {
        slot: "sidebar.scene"

        World {
            id: ridge
            readonly property real craterX: width - 92
            horizon: height - 12
            swing: 10

            PixelScene {
                anchors.fill: parent
                interval: 120
                vitals: ridge.vitals
                onDrawn: context => {
                    const mouth = Qt.point(Math.round(ridge.craterX / 3), 11);
                    const glow = ["#2c2523", "#3a2720", "#56301f", "#7a3d25"];
                    for (let y = 0; y < rows; y++) {
                        for (let x = mouth.x - 34; x < columns; x++) {
                            const heat = 1 - Math.hypot((x - mouth.x) * 0.7, y - mouth.y + 1) / 23 - Math.max(0, 1 - y / 9);
                            const step = Math.floor(heat * 4 + dither(x, y) - 0.2);
                            if (step >= 0)
                                paintPixels(context, x, y, 1, faded(glow[Math.min(3, step)]));
                        }
                    }
                    const rocks = ["#4a3a35", "#3a302e", "#302a29", "#2a2726"];
                    for (let x = 0; x < columns; x++) {
                        const far = Math.abs(x - mouth.x);
                        const slope = mouth.y + Math.max(0, far - 3) * 0.72 + 1.2 * Math.sin(far * 0.9);
                        const top = Math.round(Math.min(slope, ridge.surfaceAt(x * 3) / 3));
                        for (let y = top; y < rows; y++)
                            paintPixels(context, x, y, 1, faded(y === top ? "#8a4a33" : rocks[Math.min(3, Math.floor((y - top) / 4 + dither(x, y)))]));
                    }
                    for (let stream = 0; stream < 2; stream++) {
                        let x = mouth.x - 1 + stream * 2;
                        for (let y = mouth.y + 1; y < mouth.y + 11 + stream * 4; y++) {
                            x += (stream - 0.5) * 0.7 + 0.5 * Math.sin(y * 0.8 + stream * 2);
                            paintPixels(context, Math.round(x), y, 1, faded((y + time) % 5 ? "#df633a" : "#ffc27a"));
                        }
                    }
                    if (asleep)
                        return;
                    const flames = ["#a83a1c", "#df633a", "#ff9a4f", "#ffe0a0"];
                    const tall = 7 + 5 * agitation;
                    for (let x = -4; x <= 4; x++) {
                        const lick = tall * (1 - Math.pow(Math.abs(x) / 4.6, 1.6)) * (0.72 + 0.28 * Math.sin(time * 0.5 + x * 0.9) + 0.16 * Math.sin(time * 0.31 - x * 1.7));
                        for (let y = 0; y < lick; y++)
                            paintPixels(context, mouth.x + x, mouth.y + 1 - y, 1, flames[Math.min(3, Math.floor((1 - y / lick) * (1 - Math.abs(x) / 6) * 4.4))]);
                    }
                    for (let index = 0; index < 14 + agitation * 24; index++) {
                        const age = wrap(time * 0.016 * (1 + index % 3) + scatter(index), 1);
                        const ink = age < 0.35 ? "#ffd9a0" : age < 0.7 ? "#ff8a4f" : "#a0432a";
                        paintPixels(context, Math.round(mouth.x + (scatter(index + 40) - 0.6) * 60 * age), Math.round(mouth.y - 2 - age * mouth.y), 1, ink);
                    }
                }
            }

            PixelSprite {
                readonly property real path: ridge.wrap(ridge.travel * 1.1 + 30, ridge.craterX - 60)
                pixelSize: 2
                interval: 420
                frames: climberFrames
                inks: ({ "f": "#ff9a4f", "y": "#ffe0a0", "t": "#8a5a3e", "h": "#f2f2f2", "b": "#cfc6c2" })
                mirrored: true
                x: ridge.snap(path, 2)
                y: ridge.snap(ridge.surfaceAt(path + 8), 2) + 2 - implicitHeight
            }
        }
    }

    Override {
        slot: "kit.wallpaper"

        World {
            id: olympus
            readonly property real craterX: width * 0.66
            horizon: height * 0.82
            swing: 54

            function slopeAt(x) {
                const far = Math.abs(x - craterX) / 3;
                return height * 0.34 + 3 * (Math.max(0, far - 9) * 0.62 + 16 * (1 - Math.exp(-far / 46)) + 2 * Math.sin(far * 0.32));
            }

            PixelScene {
                anchors.fill: parent
                still: true
                vitals: olympus.vitals
                cue: olympus.outline
                onDrawn: context => {
                    const skies = ["#161414", "#1c1817", "#271d1a", "#3a241c", "#56301f", "#7a3d25"];
                    const mouth = Qt.point(olympus.craterX / 3, rows * 0.34);
                    for (let y = summit; y < rows; y++) {
                        for (let x = 0; x < columns; x++) {
                            const far = Math.hypot((x - mouth.x) * 0.62, y - mouth.y) / rows;
                            paintPixels(context, x, y, 1, skies[Math.max(0, Math.min(5, Math.floor((0.92 - far) * 5.6 + dither(x, y))))]);
                        }
                    }
                    paintStars(context, Math.round(columns / 4), 31, rows * 0.5);
                    const rocks = ["#3d3432", "#332c2b", "#2a2525", "#221f1f"];
                    for (let x = 0; x < columns; x++) {
                        const top = Math.round(olympus.slopeAt(x * 3) / 3);
                        const lit = x < mouth.x;
                        for (let y = top; y < rows; y++) {
                            const facet = Math.sin((y - top) * 0.31 + x * (lit ? 0.42 : -0.42));
                            paintPixels(context, x, y, 1, y === top ? "#8a4a33" : rocks[Math.min(3, Math.floor((y - top) / 13 + (facet > 0.4 ? 0 : 0.8) + dither(x, y) * 0.8))]);
                        }
                    }
                    for (let stream = 0; stream < 4; stream++) {
                        let x = mouth.x - 5 + stream * 4;
                        for (let y = Math.round(mouth.y) + 1; y < rows * (0.5 + 0.09 * (stream * 7 % 4)); y++) {
                            x += (stream - 1.5) * 0.32 + 0.9 * Math.sin(y * 0.3 + stream * 2);
                            paintBlock(context, Math.round(x), y, 2, 1, "#df633a");
                            paintPixels(context, Math.round(x), y, 1, "#ffc27a");
                        }
                    }
                    for (let x = 0; x < columns; x++) {
                        const top = Math.round(olympus.surfaceAt(x * 3) / 3);
                        paintBlock(context, x, top, 1, rows - top, "#171515");
                        paintPixels(context, x, top, 1, "#6b3a28");
                        if (scatter(x + 3) < 0.16) {
                            const tall = 5 + Math.floor(scatter(x + 60) * 9);
                            for (let step = 0; step < tall; step++) {
                                const breadth = 1 + 2 * Math.floor(step / 3);
                                paintBlock(context, x - (breadth >> 1), top - tall + step + 1, breadth, 1, "#171515");
                            }
                        }
                    }
                }
            }

            PixelScene {
                anchors.fill: parent
                vitals: olympus.vitals
                interval: 120
                onDrawn: context => {
                    const mouth = Qt.point(Math.round(olympus.craterX / 3), Math.round(rows * 0.34));
                    const flames = ["#a83a1c", "#df633a", "#ff9a4f", "#ffe0a0"];
                    const tall = 15 + 15 * agitation;
                    for (let x = -10; x <= 10; x++) {
                        const lick = tall * (1 - Math.pow(Math.abs(x) / 10.5, 1.6)) * (0.72 + 0.28 * Math.sin(time * 0.5 + x * 0.9) + 0.16 * Math.sin(time * 0.31 - x * 1.7));
                        for (let y = 0; y < lick; y++)
                            paintPixels(context, mouth.x + x + Math.round(Math.sin(time * 0.25 + y * 0.3) * y * 0.08), mouth.y + 2 - y, 1, flames[Math.min(3, Math.floor((1 - y / lick) * (1 - Math.abs(x) / 13) * 4.4))]);
                    }
                    for (let index = 0; index < 54 + agitation * 80; index++) {
                        const age = wrap(time * 0.013 * (1 + index % 3) + scatter(index), 1);
                        const spread = (scatter(index + 40) - 0.5) * 210 * age;
                        const ink = age < 0.35 ? "#ffd9a0" : age < 0.7 ? "#ff8a4f" : "#a0432a";
                        paintPixels(context, Math.round(mouth.x + spread + 4 * Math.sin(age * 14 + index)), Math.round(mouth.y - 4 - age * mouth.y * (0.6 + scatter(index + 80) * 0.5)), index % 5 ? 1 : 2, ink);
                    }
                }
            }

            PixelSprite {
                readonly property real path: olympus.crossing(olympus.travel * 0.9 + olympus.width * 0.24, 60)
                pixelSize: 3
                interval: 420
                frames: climberFrames
                inks: ({ "f": "#ff9a4f", "y": "#ffe0a0", "t": "#8a5a3e", "h": "#f2f2f2", "b": "#cfc6c2" })
                mirrored: true
                x: olympus.snap(path)
                y: olympus.snap(olympus.surfaceAt(path + 12)) + 3 - implicitHeight
            }
        }
    }

    Override {
        slot: "overview.realm"

        Quest {
            seed: 17
            lakes: 0.95
            deep: "#7a1f10"
            water: "#d9481f"
            foam: "#ffd27a"
            shore: "#4a3029"
            land: "#3a302e"
            grove: "#322a29"
            hill: "#4b3d39"
            trail: "#8a6a58"
            plank: "#5a3426"
            flora: [{ art: Flora.rock, inks: { "h": "#8a7a74", "g": "#5f534f", "G": "#40383a" } }, { art: Flora.pine, inks: { "h": "#4a4a4a", "g": "#5b4037", "G": "#3f2d29", "t": "#2a1f1d" } }, { art: Flora.rock, inks: { "h": "#6d605b", "g": "#4d4341", "G": "#352e2f" } }]
            landmarks: [{ art: Flora.vent, inks: { "y": "#ffe0a0", "r": "#ff7a3a", "h": "#7a6a64", "g": "#594c49", "G": "#3d3433" }, many: 6 }]
            hero: climberFrames
            heroInks: ({ "f": "#ff9a4f", "y": "#ffe0a0", "t": "#8a5a3e", "h": "#f2f2f2", "b": "#cfc6c2" })
            heroColor: "#cfc6c2"
            heroFlipped: true
            heroSize: 6
        }
    }
}
