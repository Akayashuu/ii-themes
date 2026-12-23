import QtQuick
import qs.modules.kit.core

Realm {
    id: root
    property color wall: Qt.darker(Qt.tint(Style.card, Qt.alpha(Style.accent, 0.16)), 1.05)
    property color motif: Qt.tint(wall, Qt.alpha(root.flare, 0.1))
    property color shelf: Qt.tint("#3a2618", Qt.alpha(Style.accent, 0.12))
    property var shells: ["#6b4326", "#8d8a80", "#2f3238", Qt.darker(Style.accent, 1.9), "#7a2f2a", "#39523f"]
    property string game: ""
    ground: wall
    readonly property int floors: Math.max(1, Math.round(Math.sqrt(atlas.capacity / 1.2)))
    readonly property var rowsOf: Array.from({ length: floors }, (unused, floor) => Math.round(atlas.capacity * (floor + 1) / floors) - Math.round(atlas.capacity * floor / floors))
    readonly property real ceiling: Math.max(104 * unit, atlas.lift - 14 * unit)
    readonly property real storey: (height - ceiling - 14 * unit) / floors
    readonly property real screenWidth: Math.min((storey - 104 * unit) * aspect, width / Math.max(...rowsOf) - 122 * unit)
    readonly property real dashboard: 74 * unit

    berth: place => {
        const [floor, seat] = seatOf(place - atlas.firstPlace);
        const pitch = width / Math.max(...rowsOf);
        const size = screenWidth * (place === atlas.current ? 1 : 0.94 - (place * 7 % 3) * 0.035);
        const tall = size / aspect;
        const middle = width / 2 + (seat - (rowsOf[floor] - 1) / 2) * pitch;
        return { x: middle - (size + dashboard) / 2, y: ledge(floor) - tall - 46 * unit, width: size, height: tall, depth: 1 };
    }

    function ledge(floor) {
        return ceiling + storey * (floor + 1) - 18 * unit;
    }

    function seatOf(index) {
        let floor = 0;
        while (floor < rowsOf.length - 1 && index >= rowsOf[floor])
            index -= rowsOf[floor++];
        return [floor, index];
    }

    Plot {
        look: [root.wall, root.motif, root.shelf, root.storey]
        onDrawn: context => {
            paintBlock(context, 0, 0, columns, rows, root.wall);
            for (let y = 0; y < rows; y += 14) {
                for (let x = y / 14 % 2 * 10; x < columns; x += 20) {
                    paintBlock(context, x + 2, y + 2, 1, 5, root.motif);
                    paintBlock(context, x, y + 4, 5, 1, root.motif);
                }
            }
            for (let floor = 0; floor < root.floors; floor++) {
                const top = Math.round(root.ledge(floor) / grain);
                paintBlock(context, 0, top, columns, 1, Qt.lighter(root.shelf, 1.5));
                paintBlock(context, 0, top + 1, columns, 4, root.shelf);
                paintBlock(context, 0, top + 5, columns, 3, Qt.alpha("#000000", 0.35));
            }
        }
    }

    casing: Component {
        Item {
            id: set
            required property var spot
            readonly property color shell: root.shells[(spot.place * 5 + 1) % root.shells.length]
            readonly property color dim: Qt.darker(shell, 1.5)
            readonly property color shine: Qt.lighter(shell, 1.35)
            readonly property real rim: Math.round(18 * root.unit)
            readonly property real panel: root.dashboard
            readonly property int knob: Math.max(10, Math.round(30 * root.unit))

            Repeater {
                model: set.spot.place % 3 === 1 ? 0 : 2
                delegate: Rectangle {
                    required property int index
                    x: set.width / 2 + (index ? 10 : -10)
                    y: -set.rim - height + 6
                    width: 4
                    height: 54 * root.unit
                    color: "#a9a9a9"
                    rotation: index ? 34 : -28
                    transformOrigin: Item.Bottom
                    antialiasing: false
                }
            }
            Rectangle {
                x: -set.rim - 6
                y: -set.rim - 6
                width: set.width + set.rim * 2 + set.panel + 12
                height: set.height + set.rim * 2 + 12
                visible: set.spot.lit
                color: root.flare
            }
            Repeater {
                model: 2
                delegate: Rectangle {
                    required property int index
                    x: index ? set.width + set.panel - width - 30 : 30
                    y: set.height + set.rim
                    width: 34 * root.unit
                    height: 28 * root.unit
                    color: set.dim
                }
            }
            Rectangle {
                id: hull
                x: -set.rim
                y: -set.rim
                width: set.width + set.rim * 2 + set.panel
                height: set.height + set.rim * 2
                color: set.shell

                Rectangle {
                    width: parent.width
                    height: 4
                    color: set.shine
                }
                Rectangle {
                    y: parent.height - height
                    width: parent.width
                    height: 6
                    color: set.dim
                }
                Repeater {
                    model: 5
                    delegate: Rectangle {
                        required property int index
                        x: set.width + set.rim * 1.6
                        y: hull.height - 24 - index * 10
                        width: set.panel - set.rim * 0.4
                        height: 4
                        color: set.dim
                    }
                }
            }
            Rectangle {
                x: -8
                y: -8
                width: set.width + 16
                height: set.height + 16
                color: "#0b0b0c"
            }
            Repeater {
                model: 2
                delegate: Rectangle {
                    required property int index
                    x: set.width + set.rim * 0.8 + (set.panel - width) / 2
                    y: 50 * root.unit + index * set.knob * 1.5
                    width: set.knob
                    height: set.knob
                    radius: set.knob / 2
                    color: "#1d1d1f"

                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 4
                        height: parent.height
                        color: "#d8d4c8"
                        rotation: set.spot.place * 47 + parent.index * 80
                    }
                }
            }
            Rectangle {
                x: set.width + set.rim * 0.8 + (set.panel - width) / 2
                width: 34 * root.unit
                height: 30 * root.unit
                color: "#120b08"

                PixelText {
                    anchors.centerIn: parent
                    pixelSize: Math.max(1, Math.round(2.4 * root.unit))
                    text: set.spot.place
                    color: set.spot.current ? "#ff5a3c" : "#ffb35a"
                }
            }
            Loader {
                active: !set.spot.settled
                sourceComponent: root.game && set.spot.place % 2 ? cartridge : snow

                Component {
                    id: snow
                    Item {
                        width: set.width
                        height: set.height

                        Snow {
                            seed: set.spot.place * 0.137
                            mode: Math.floor(set.spot.place / 3) % 3
                            tint: root.flare
                        }
                    }
                }
                Component {
                    id: cartridge
                    Arcade {
                        width: set.width
                        height: set.height
                        game: root.game
                        time: set.spot.place * 137
                        tint: root.flare
                    }
                }
            }
        }
    }

    cover: Component {
        Item {
            id: glass
            required property var spot

            Repeater {
                model: Math.floor(glass.height / 6)
                delegate: Rectangle {
                    required property int index
                    y: index * 6
                    width: glass.width
                    height: 2
                    color: Qt.alpha("#000000", 0.16)
                }
            }
            Repeater {
                model: 12
                delegate: Rectangle {
                    required property int index
                    readonly property int step: index % 3
                    readonly property int corner: Math.floor(index / 3)
                    width: [18, 9, 5][step]
                    height: [5, 9, 18][step]
                    x: corner % 2 ? glass.width - width : 0
                    y: corner > 1 ? glass.height - height : 0
                    color: "#0b0b0c"
                }
            }
            Rectangle {
                x: 22
                y: 16
                visible: !glass.spot.settled
                width: channel.implicitWidth + 16
                height: channel.implicitHeight + 12
                color: Qt.alpha("#000000", 0.72)

                PixelText {
                    id: channel
                    anchors.centerIn: parent
                    pixelSize: Math.max(2, Math.round(4 * root.unit))
                    text: `CH ${glass.spot.place}`
                    color: "#7dff9a"
                }
            }
        }
    }
}
