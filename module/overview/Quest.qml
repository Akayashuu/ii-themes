import QtQuick
import qs.modules.kit.core

Realm {
    id: root
    property color deep: Qt.darker(Style.accent, 2.6)
    property color water: Qt.darker(Style.accent, 1.9)
    property color foam: Style.text
    property color shore: "#d8c08a"
    property color land: "#6f9a56"
    property color grove: "#55803f"
    property color hill: "#93b86a"
    property color trail: "#c9a566"
    property color trailEdge: Qt.darker(trail, 1.7)
    property color plank: "#7a4c2a"
    property color podium: flare
    property real seed: 1
    property real lakes: 0.5
    property real wild: 1
    property var flora: [{ art: Flora.tree, inks: { "h": "#8fc46a", "g": "#5f9a4a", "G": "#3f7236", "t": "#5a3a22" } }, { art: Flora.bush, inks: { "h": "#8fc46a", "g": "#5f9a4a", "G": "#3f7236" } }]
    property var landmarks: []
    property var hero: Flora.cat
    property var heroInks: ({ "#": "#ff8a3d", "e": "#ffffff", "k": "#1a1a1a", "o": "#ff86b8", "w": "#ffffff" })
    property color heroColor: Style.accent
    property color heroShine: Style.text
    property int heroSize: 6
    property bool heroFlipped: false
    property var flyer: null
    property var flyerInks: ({})
    readonly property int lines: Math.max(1, Math.round(atlas.capacity / 5))
    readonly property int perLine: Math.ceil(atlas.capacity / lines)
    readonly property real pitch: width * 0.95 / perLine
    readonly property real line: (height - 100 * unit) / lines
    readonly property real breadth: Math.min(pitch * 0.9, (line - 250 * unit) * aspect)
    readonly property var route: chartRoute()
    property real stride: knotOf(Footing.lastOn(atlas.screen?.name, atlas.current))

    ground: Style.barGround
    unfolding: 340
    origin: (place, home) => {
        const at = padOf(place);
        return { x: at.x - 10, y: at.y - 10, width: 20, height: 12, depth: home.depth };
    }
    berth: place => {
        const at = seatOf(place);
        const size = breadth * (place === atlas.current ? 1.04 : 0.94);
        const box = framed(at.x, 0, size, 1 + at.line);
        box.y = at.y - box.height;
        return box;
    }

    Component.onCompleted: walkHome()

    Connections {
        target: root.atlas
        function onCurrentChanged() {
            root.walkHome();
        }
    }

    NumberAnimation {
        id: walk
        target: root
        property: "stride"
        easing.type: Easing.InOutSine
    }

    function walkHome() {
        const goal = knotOf(atlas.current);
        const span = Math.abs(goal - stride);
        Footing.tread(atlas.screen?.name, atlas.current);
        walk.stop();
        if (!Style.animated || span < 0.01) {
            stride = goal;
            return;
        }
        walk.from = stride;
        walk.to = goal;
        walk.duration = Math.min(1500, 380 + span * 190);
        walk.start();
    }

    function seatOf(place) {
        const index = place - atlas.firstPlace;
        const floor = Math.floor(index / perLine);
        const step = index % perLine;
        const column = floor % 2 ? perLine - 1 - step : step;
        return { x: width / 2 + (column - (perLine - 1) / 2) * pitch, y: 100 * unit + line * floor + line * 0.72 - 66 * unit + (column % 2 ? 26 : -26) * unit, line: floor };
    }

    function padOf(place) {
        const at = seatOf(place);
        return Qt.point(at.x, at.y + 78 * unit);
    }

    function knotOf(place) {
        const index = Math.max(0, Math.min(atlas.capacity - 1, place - atlas.firstPlace));
        return index + Math.floor(index / perLine);
    }

    function chartRoute() {
        const knots = [];
        for (let index = 0; index < atlas.capacity; index++) {
            const at = padOf(atlas.firstPlace + index);
            if (index && index % perLine === 0) {
                const before = knots[knots.length - 1];
                const right = Math.floor(index / perLine) % 2 === 1;
                knots.push(Qt.point(right ? width - 22 * unit : 22 * unit, (before.y + at.y) / 2));
            }
            knots.push(at);
        }
        return knots;
    }

    function along(place) {
        const last = route.length - 1;
        const from = Math.max(0, Math.min(last - 1, Math.floor(place)));
        const part = Math.max(0, Math.min(1, place - from));
        const [a, b, c, d] = [route[Math.max(0, from - 1)], route[from], route[Math.min(last, from + 1)], route[Math.min(last, from + 2)]];
        const bend = axis => b[axis] + 0.5 * part * (c[axis] - a[axis] + part * (2 * a[axis] - 5 * b[axis] + 4 * c[axis] - d[axis] + part * (3 * (b[axis] - c[axis]) + d[axis] - a[axis])));
        return Qt.point(Math.min(width - 18, bend("x")), bend("y"));
    }

    Isle {
        id: isle
        interval: 110
        seed: root.seed
        lakes: root.lakes
        deep: root.deep
        water: root.water
        foam: root.foam
        shore: root.shore
        land: root.land
        grove: root.grove
        hill: root.hill
    }

    Plot {
        look: [root.route, root.trail, root.flora]

        function grit(x, y) {
            const part = value => value - Math.floor(value);
            const a = part(x * 0.1031);
            const b = part(y * 0.1031);
            const sum = a * (b + 33.33) + b * (a + 33.33) + a * (a + 33.33);
            return part((a + sum + b + sum) * (a + sum));
        }

        function noise(x, y) {
            const left = Math.floor(x);
            const top = Math.floor(y);
            const ease = value => value * value * (3 - 2 * value);
            const across = ease(x - left);
            const down = ease(y - top);
            const high = grit(left, top) * (1 - across) + grit(left + 1, top) * across;
            const low = grit(left, top + 1) * (1 - across) + grit(left + 1, top + 1) * across;
            return high * (1 - down) + low * down;
        }

        function cloud(x, y) {
            return noise(x, y) * 0.55 + noise(x * 2.1 + 7.3, y * 2.1 + 7.3) * 0.3 + noise(x * 4.3 + 19.1, y * 4.3 + 19.1) * 0.15;
        }

        function ramp(from, to, value) {
            const part = Math.max(0, Math.min(1, (value - from) / (to - from)));
            return part * part * (3 - 2 * part);
        }

        function heightAt(x, y) {
            const edge = Math.min(x, columns - x, Math.min(y, rows - y) * 1.1);
            const bank = ramp(4, 30, edge + (cloud(x / 17 + root.seed, y / 17 + root.seed) - 0.5) * 34);
            return bank - ramp(0.66, 0.74, cloud(x / 46 + root.seed * 3.1, y / 46 + root.seed * 3.1)) * root.lakes;
        }

        onDrawn: context => {
            const steps = [];
            for (let index = 0; index <= (root.route.length - 1) * 60; index++) {
                const at = root.along(index / 60);
                steps.push([Math.round(at.x / grain), Math.round(at.y / grain), index]);
            }
            steps.forEach(([x, y]) => paintBlock(context, x - 3, y - 2, 7, 6, root.trailEdge));
            steps.forEach(([x, y, index]) => {
                const dry = heightAt(x, y) > 0.5;
                paintBlock(context, x - 2, y - 2, 5, 4, dry ? root.trail : index % 4 < 2 ? root.plank : Qt.lighter(root.plank, 1.3));
            });
            steps.forEach(([x, y, index]) => {
                if (index % 5 === 0)
                    paintBlock(context, x - 1 + index % 3, y - 1 + index % 2, 1, 1, Qt.lighter(root.trail, 1.18));
            });

            const boxes = root.places.map(place => {
                const box = root.berth(place);
                return [box.x / grain - 7, box.y / grain - 5, (box.x + box.width) / grain + 7, (box.y + box.height) / grain + 26];
            });
            const clear = (x, y, wide, tall) => !boxes.some(([left, top, right, bottom]) => x + wide > left && x < right && y > top && y - tall < bottom) && !steps.some(([left, top], index) => index % 6 === 0 && left > x - 5 && left < x + wide + 5 && top > y - tall && top < y + 5) && !(y < 25 && x + wide > columns / 2 - 58 && x < columns / 2 + 58);
            const planted = [];
            const roomy = (x, y, wide) => !planted.some(item => Math.abs(item.x + item.wide / 2 - x - wide / 2) < (item.wide + wide) / 2 && Math.abs(item.y - y) < 7);
            const plant = (item, x, y) => {
                const wide = item.art[0].length;
                const tall = item.art.length;
                if (x < 2 || x + wide > columns - 2 || y - tall < 2 || heightAt(x + wide / 2, y) < 0.8 || heightAt(x, y) < 0.8 || heightAt(x + wide, y) < 0.8 || !clear(x, y, wide, tall) || !roomy(x, y, wide))
                    return false;
                planted.push({ item, x, y, wide, tall });
                return true;
            };
            root.landmarks.forEach((item, index) => {
                let left = item.many ?? 2;
                for (let attempt = 0; attempt < 160 && left > 0; attempt++) {
                    if (plant(item, Math.floor(scatter(attempt * 3 + index * 71 + root.seed) * columns), Math.floor(scatter(attempt * 5 + index * 37 + 9 + root.seed) * rows)))
                        left--;
                }
            });
            for (let attempt = 0; attempt < 420 * root.wild; attempt++) {
                const x = Math.floor(scatter(attempt + root.seed * 11) * columns);
                const y = Math.floor(scatter(attempt + 900 + root.seed * 7) * rows);
                const kind = root.flora[Math.floor(cloud(x / 30 + 5, y / 30) * 2.2 * root.flora.length + scatter(attempt) * 0.8) % root.flora.length];
                plant(kind, x, y);
            }
            planted.sort((one, other) => one.y - other.y).forEach(({ item, x, y, wide, tall }) => {
                paintBlock(context, x + 1, y - 1, wide, 2, Qt.alpha("#000000", 0.22));
                item.art.forEach((row, down) => {
                    for (let column = 0; column < row.length; column++) {
                        const ink = item.inks[row[column]];
                        if (ink)
                            paintPixels(context, x + column, y - tall + down, 1, ink);
                    }
                });
            });
        }
    }

    Repeater {
        model: root.places
        delegate: Item {
            id: pad
            required property int modelData
            readonly property point at: root.padOf(modelData)
            readonly property bool settled: root.atlas.settled.includes(modelData)
            readonly property bool current: modelData === root.atlas.current
            readonly property color tone: current ? root.podium : settled ? Qt.tint(root.flare, Qt.alpha(root.plank, 0.35)) : "#a9a49a"
            readonly property int wide: Math.round((current ? 26 : 22) * root.unit) * 4
            x: Math.round(at.x / 4) * 4 - wide / 2
            y: Math.round(at.y / 4) * 4 - 16
            z: 40
            width: wide
            height: 40
            visible: !root.searching

            Rectangle {
                x: 8
                y: 4
                width: parent.width - 16
                height: 40
                color: Qt.alpha("#000000", 0.45)
            }
            Rectangle {
                y: 8
                width: parent.width
                height: 24
                color: Qt.darker(pad.tone, 1.8)
            }
            Rectangle {
                x: 8
                width: parent.width - 16
                height: 36
                color: Qt.darker(pad.tone, 1.8)
            }
            Rectangle {
                x: 4
                y: 4
                width: parent.width - 8
                height: 20
                color: pad.tone
            }
            Rectangle {
                x: 12
                width: parent.width - 24
                height: 28
                color: pad.tone
            }
            Rectangle {
                x: 16
                y: 4
                width: parent.width / 3
                height: 4
                color: Qt.lighter(pad.tone, 1.4)
            }
        }
    }

    PixelSprite {
        id: walker
        readonly property point at: root.along(root.stride)
        readonly property bool walking: walk.running
        readonly property real drop: at.y - height - 4 * root.unit
        property real before: at.x
        parent: root.stage
        z: 950
        x: Math.round(at.x - width / 2)
        y: Math.round(drop)
        pixelSize: Math.max(2, Math.round(root.heroSize * root.unit))
        frames: root.hero
        inks: root.heroInks
        color: root.heroColor
        highlight: root.heroShine
        interval: walking ? 110 : 520
        onAtChanged: {
            if (Math.abs(at.x - before) < 2)
                return;
            mirrored = at.x < before !== root.heroFlipped;
            before = at.x;
        }
    }

    PixelSprite {
        id: bird
        property real flown: 0.2
        visible: root.flyer !== null
        frames: root.flyer ?? [[""]]
        inks: root.flyerInks
        pixelSize: 4
        interval: 260
        x: Math.round((flown * (root.width + 400) - 200) / 4) * 4
        y: Math.round((root.height * 0.52 + Math.sin(flown * 9) * 30) / 4) * 4

        Timer {
            running: bird.visible && Style.animated
            repeat: true
            interval: 60
            onTriggered: bird.flown = (bird.flown + 0.0016) % 1
        }
    }

    casing: Component {
        Item {
            id: sign
            required property var spot
            readonly property color wood: spot.lit ? root.flare : root.plank
            readonly property int rim: spot.current ? 12 : 8

            Repeater {
                model: 2
                delegate: Rectangle {
                    required property int index
                    x: sign.width * (index ? 0.82 : 0.18) - width / 2
                    y: sign.height
                    width: 16
                    height: 44 * root.unit
                    color: Qt.darker(root.plank, 1.5)
                }
            }
            Rectangle {
                x: -sign.rim + 8
                y: -sign.rim + 10
                width: sign.width + sign.rim * 2
                height: sign.height + sign.rim * 2
                color: Qt.alpha("#000000", 0.3)
            }
            Rectangle {
                x: -sign.rim
                y: -sign.rim
                width: sign.width + sign.rim * 2
                height: sign.height + sign.rim * 2
                color: Qt.darker(sign.wood, 1.35)
            }
            Rectangle {
                x: -sign.rim
                y: -sign.rim
                width: sign.width + sign.rim * 2
                height: sign.height + sign.rim * 2 - 4
                color: sign.wood
            }
            Rectangle {
                anchors.fill: parent
                color: Qt.tint(Style.barGround, Qt.alpha(root.flare, sign.spot.coveted ? 0.3 : 0.04))
            }
            AtlasNumber {
                spot: sign.spot
            }
        }
    }

    cover: Component {
        Item {
            id: plate
            required property var spot

            AtlasTag {
                x: -8
                y: -10
                visible: plate.spot.settled
                place: plate.spot.place
                current: plate.spot.current
            }
        }
    }
}
