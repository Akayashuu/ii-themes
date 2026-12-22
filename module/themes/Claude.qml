import QtQuick
import qs.modules.common
import qs.modules.kit.core
import qs.modules.kit.promethee

Theme {
    card: "#1f1e1b"
    accent: "#d97757"
    text: "#f0eee6"

    readonly property var critterFrames: [
        [
            "..##########..",
            "..##########..",
            "..##e####e##..",
            "####e####e####",
            "##############",
            "..##########..",
            "..##########..",
            "..#.#....#.#..",
            "..#.#....#.#.."
        ],
        [
            "..##########..",
            "..##########..",
            "..##e####e##..",
            "####e####e####",
            "##############",
            "..##########..",
            "..##########..",
            "...#.#..#.#...",
            "...#.#..#.#..."
        ],
        [
            "..##########..",
            "..##########..",
            "..##########..",
            "##############",
            "##############",
            "..##########..",
            "..##########..",
            "..#.#....#.#..",
            "..#.#....#.#.."
        ]
    ]

    Override {
        slot: "promethee.badge"

        Item {
            id: badge
            property bool pressed: false
            property int holdDuration: 550
            implicitWidth: Style.vertical ? Appearance.sizes.verticalBarWidth : critter.implicitWidth
            implicitHeight: critter.implicitHeight

            Grid {
                id: critter
                anchors.centerIn: parent
                columns: Style.vertical ? 1 : 2
                spacing: Style.vertical ? 3 : 7
                horizontalItemAlignment: Grid.AlignHCenter
                verticalItemAlignment: Grid.AlignVCenter
                scale: badge.pressed && Promethee.session ? 0.82 : 1

                Behavior on scale {
                    NumberAnimation {
                        duration: badge.pressed ? badge.holdDuration : 160
                        easing.type: Easing.OutCubic
                    }
                }

                PixelSprite {
                    color: Promethee.available ? Style.accent : Style.muted
                    frames: Promethee.running ? critterFrames.slice(0, 2) : critterFrames.slice(2)
                }
                KitLabel {
                    font.pixelSize: 12
                    color: Style.accent
                    text: Style.vertical ? Promethee.formatCompact(Promethee.session ? Promethee.elapsed : Promethee.todaySeconds) : Promethee.summary
                }
            }
        }
    }

    scene: PixelScene {
        property real walked: 12
        property real turned: 0
        readonly property int floor: rows - 3

        function paintSpark(context) {
            const centreX = 70;
            const centreY = 11;
            for (let ray = 0; ray < 11; ray++) {
                const angle = turned + ray * Math.PI * 2 / 11;
                const pulse = 1 + 0.18 * Math.sin(time * 0.25 + ray * 2.1);
                const reach = asleep ? 3 : (4 + level * 7) * pulse;
                for (let distance = 0; distance < reach; distance += 0.5)
                    paintBlock(context, centreX + Math.cos(angle) * distance, centreY + Math.sin(angle) * distance, distance < reach * 0.6 ? 2 : 1, 1, tint);
            }
        }

        function paintThoughts(context) {
            for (let index = 0; index < 14; index++) {
                const rise = wrap(scatter(index) * floor + time * (0.05 + agitation * 0.3), floor);
                const ink = blend(Style.card, tint, 0.2 + 0.4 * scatter(index + 9));
                paintPixels(context, Math.floor(scatter(index + 20) * columns), Math.floor(floor - rise), 1 + index % 3, ink);
            }
        }

        function paintCritter(context) {
            const lane = 42;
            const x = asleep ? 18 : 3 + Math.floor(bounce(walked, lane));
            const critter = critterFrames[asleep ? 2 : Math.floor(walked / 2) % 2];
            const hop = awake && time % 60 < 8 ? Math.round(Math.sin(time % 60 / 8 * Math.PI) * 4) : 0;
            paintSprite(context, critter, x, floor - critter.length - hop, { "#": faded("#d97757"), "e": "#1f1e1b" }, faded("#e89a7e"));
            if (asleep)
                paintSnore(context, x + 16, floor - 9);
        }

        onAdvanced: {
            walked += 0.25 + agitation * 1.6;
            turned += asleep ? 0 : 0.02 + agitation * 0.2;
        }
        onDrawn: context => {
            paintThoughts(context);
            paintSpark(context);
            paintBlock(context, 0, floor, columns, 1, Style.muted);
            paintCritter(context);
        }
    }
}
