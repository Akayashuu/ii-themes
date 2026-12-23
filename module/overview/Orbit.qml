import QtQuick
import qs.modules.kit.core

Realm {
    id: root
    property Component heart: Component {
        Globe {
            girth: 38 * root.unit
            lift: root.eye
        }
    }
    property var tracers: [Style.skin.glow, Style.accent, Style.skin.edge]
    readonly property real eye: 0.4
    readonly property var halt: [[0, 0.745, 0.345], [0.29, 0.655, 0.2], [0.41, 0.41, 0.165], [0.318, 0.205, 0.14], [0.155, 0.165, 0.118], [0, 0.155, 0.112]]
    readonly property real crowd: Math.min(1, 10 / atlas.capacity)
    readonly property real crowding: {
        const [, down, breadth] = halt[5];
        return Math.max(0, atlas.lift + 12 - height * down + width * breadth * crowd / aspect / 2) * 1.3;
    }
    property int aim: 0
    property bool poised: false
    property real turn: aim

    unfolding: 420
    origin: (place, home) => framed(width / 2, height * eye, 24, home.depth)
    berth: place => {
        const away = (offset(place) + (1 - reveal) * 1.6) / atlas.capacity * 10;
        const [across, down, breadth] = track(away);
        return framed(width * (0.5 + across), height * down + crowding * (1 - down / halt[0][1]), width * breadth * crowd, 12 - Math.abs(folded(away)) * 2);
    }

    onWheeled: steps => aim += steps
    Component.onCompleted: {
        aim = atlas.current - atlas.firstPlace;
        poised = true;
    }

    Connections {
        target: root.atlas
        function onCurrentChanged() {
            root.follow();
        }
    }

    Behavior on turn {
        enabled: root.poised && Style.animated
        NumberAnimation {
            duration: 340
            easing.type: Easing.OutCubic
        }
    }

    function follow() {
        aim += nearest(atlas.current - atlas.firstPlace - aim, atlas.capacity);
    }

    function nearest(distance, span) {
        return distance - Math.round(distance / span) * span;
    }

    function offset(place) {
        return nearest(place - atlas.firstPlace - turn, atlas.capacity);
    }

    function folded(away) {
        return nearest(away, 10);
    }

    function stop(index) {
        const side = nearest(index, 10);
        const [across, down, breadth] = halt[Math.abs(side)];
        return [side < 0 ? -across : across, down, breadth];
    }

    function track(away) {
        const from = Math.floor(away);
        const part = away - from;
        const knots = [stop(from - 1), stop(from), stop(from + 1), stop(from + 2)];
        return [0, 1, 2].map(axis => {
            const [a, b, c, d] = knots.map(knot => knot[axis]);
            return b + 0.5 * part * (c - a + part * (2 * a - 5 * b + 4 * c - d + part * (3 * (b - c) + d - a)));
        });
    }

    Loader {
        anchors.fill: parent
        sourceComponent: root.heart
    }

    Plot {
        look: root.tracers
        onDrawn: context => {
            for (let index = 0; index < 420; index++) {
                const [across, down] = root.track(index / 42);
                if (index % 6 < 3)
                    paintBlock(context, columns * (0.5 + across), rows * down, 1, 1, Qt.alpha(root.tracers[0], 0.45));
            }
        }
    }

    Repeater {
        model: 9
        delegate: Rectangle {
            id: mote
            required property int index
            readonly property var path: root.track(index * 1.13 + drift.lap * (1 + index % 3 * 0.4))
            readonly property int side: (path[2] > 0.18 ? 12 : 8) + (index % 3 === 0 ? 4 : 0)
            x: Math.round(root.width * (0.5 + path[0]) / 4) * 4 - side / 2
            y: Math.round(root.height * path[1] / 4) * 4 - side / 2
            width: side
            height: side
            color: root.tracers[index % root.tracers.length]
        }
    }

    Timer {
        id: drift
        property real lap: 0
        running: root.visible && Style.animated
        repeat: true
        interval: 60
        onTriggered: lap += 0.006
    }

    casing: Component {
        Item {
            id: capsule
            required property var spot
            readonly property color tone: spot.lit ? root.flare : Qt.tint(Style.barGround, Qt.alpha(Style.skin.glow, 0.45))
            readonly property int thick: spot.current ? 4 : 3

            Rectangle {
                anchors.fill: parent
                anchors.margins: -capsule.thick * 3
                visible: capsule.spot.lit
                color: "transparent"
                border.width: capsule.thick
                border.color: Qt.alpha(root.flare, 0.35)
            }
            Rectangle {
                anchors.fill: parent
                anchors.margins: -capsule.thick
                color: capsule.tone
            }
            Rectangle {
                anchors.fill: parent
                color: Qt.tint(Style.barGround, Qt.alpha(Style.skin.glow, capsule.spot.lit ? 0.1 : 0.02))
            }
            Repeater {
                model: capsule.spot.settled ? 0 : 18
                delegate: Rectangle {
                    required property int index
                    x: Math.round(root.toss(index + capsule.spot.place * 31) * (capsule.width - 8) / 4) * 4
                    y: Math.round(root.toss(index + capsule.spot.place * 31 + 500) * (capsule.height - 8) / 4) * 4
                    width: index % 5 ? 3 : 6
                    height: width
                    color: Qt.alpha(Style.skin.ink, 0.35)
                }
            }
            AtlasNumber {
                spot: capsule.spot
            }
        }
    }

    cover: Component {
        Item {
            id: plaque
            required property var spot

            AtlasTag {
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height - height / 2
                visible: plaque.spot.settled
                place: plaque.spot.place
                current: plaque.spot.current
            }
        }
    }
}
