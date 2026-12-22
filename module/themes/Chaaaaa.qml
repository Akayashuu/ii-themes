import QtQuick
import qs.modules.common
import qs.modules.kit.core
import qs.modules.kit.machines
import qs.modules.kit.promethee
import qs.modules.kit.themes.chaaaaa
import qs.services
import "chaaaaa/chatto.js" as Chatto

Theme {
    id: theme
    card: "#fff8ee"
    accent: "#ff6200"
    text: "#151515"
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
            music: "Ronron",
            day: "Ma journée",
            tasks: "À faire (ou pas)",
            promethee: "Chaaaaa",
            level: "Ronronnement",
            apps: "Chattos du jour",
            crypto: "Balade 24 h",
            coins: "Troupeau",
            portfolio: "Croquettes"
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
                            text: pasture.asleep ? "Chatto fait la sieste" : pasture.machine.status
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
                spacing: Style.vertical ? 1 : 7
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
                    font.pixelSize: 12
                    font.weight: Font.Bold
                    color: coats.orange
                    text: Style.vertical ? Promethee.formatCompact(Promethee.session ? Promethee.elapsed : Promethee.todaySeconds) : Promethee.summary
                }
            }
        }
    }

    scene: Valley {}
}
