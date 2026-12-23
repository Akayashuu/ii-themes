import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.core

Item {
    id: root
    required property var blips
    property bool seeking: false
    property string origin: "desktop_windows"
    property string watched: ""
    readonly property var skin: Style.skin
    readonly property int grain: Style.pixelated ? 3 : 2
    readonly property real reachX: width / 2 - 24
    readonly property real reachY: height - 40
    readonly property real footX: width / 2
    readonly property real footY: height - 18
    readonly property real sweep: 90 + 84 * Math.sin(Drawer.beat * 0.07)
    readonly property var placed: {
        const sorted = blips.slice(0, 14).sort((left, right) => scatter(left.key) - scatter(right.key));
        return sorted.map((blip, index) => Object.assign({ angle: 12 + 156 * (index + 0.5) / sorted.length }, blip));
    }

    signal picked(string key)

    implicitHeight: 164

    function scatter(key) {
        let sum = 7;
        for (const character of key)
            sum = (sum * 31 + character.charCodeAt(0)) % 9973;
        return sum;
    }

    function pointX(angle, reach) {
        return footX - Math.cos(angle * Math.PI / 180) * reachX * reach;
    }

    function pointY(angle, reach) {
        return footY - Math.sin(angle * Math.PI / 180) * reachY * reach;
    }

    function stamp(context, x, y, ink) {
        context.fillStyle = ink;
        const column = Math.round(x / grain) * grain;
        const row = Math.round(y / grain) * grain;
        context.fillRect(column, row, grain, grain);
    }

    Canvas {
        readonly property var look: [root.skin.ink, root.grain, width, height]
        anchors.fill: parent
        antialiasing: false
        onLookChanged: requestPaint()
        onPaint: {
            const context = getContext("2d");
            context.reset();
            for (const ring of [0.25, 0.5, 0.75, 1]) {
                const step = 3.4 / ring;
                for (let angle = 0; angle <= 180; angle += step)
                    root.stamp(context, root.pointX(angle, ring), root.pointY(angle, ring), Qt.alpha(root.skin.ink, 0.34));
            }
            for (let x = 0; x < width; x += root.grain * 3)
                root.stamp(context, x, root.footY, Qt.alpha(root.skin.ink, 0.34));
        }
    }

    Canvas {
        id: beam
        readonly property var frame: [Drawer.beat, root.placed, root.seeking, root.skin.glow]
        anchors.fill: parent
        antialiasing: false
        onFrameChanged: requestPaint()
        onPaint: {
            const context = getContext("2d");
            context.reset();
            if (root.seeking) {
                const drift = Math.cos(Drawer.beat * 0.07) > 0 ? -1 : 1;
                for (let trail = 0; trail < 7; trail++) {
                    const angle = root.sweep + drift * trail * 2.6;
                    if (angle < 0 || angle > 180)
                        continue;
                    for (let reach = 0.12; reach <= 1; reach += 0.03)
                        root.stamp(context, root.pointX(angle, reach), root.pointY(angle, reach), Qt.alpha(root.skin.glow, 0.8 - trail * 0.11));
                }
            }
            for (const blip of root.placed.filter(blip => blip.lit)) {
                for (let step = 0; step < 14; step++) {
                    const reach = blip.reach * (step + 1) / 15;
                    root.stamp(context, root.pointX(blip.angle, reach), root.pointY(blip.angle, reach), Qt.alpha(root.skin.glow, (step + 280 - Drawer.beat % 280) % 5 < 2 ? 1 : 0.3));
                }
            }
        }
    }

    Repeater {
        model: root.placed
        delegate: MouseArea {
            id: blip
            required property var modelData
            readonly property bool lit: modelData.lit
            readonly property bool stressed: containsMouse || root.watched === modelData.key
            readonly property bool swept: root.seeking && Math.abs(root.sweep - modelData.angle) < 12
            x: Math.round(root.pointX(modelData.angle, modelData.reach) - width / 2)
            y: Math.round(root.pointY(modelData.angle, modelData.reach) - height / 2)
            z: stressed ? 2 : lit ? 1 : 0
            width: 24
            height: 24
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.picked(modelData.key)

            Slab {
                anchors.fill: parent
                raised: false
                color: blip.lit || blip.stressed ? root.skin.glow : Qt.tint(Style.barGround, Qt.alpha(root.skin.ink, blip.swept ? 0.5 : 0.24))
            }
            KitIcon {
                anchors.centerIn: parent
                name: blip.modelData.icon
                iconSize: 16
                lively: blip.lit
                color: blip.lit || blip.stressed ? root.skin.facing(root.skin.glow) : root.skin.ink
            }
            Rectangle {
                visible: blip.stressed
                x: Math.max(-blip.x, Math.min(root.width - blip.x - width, (blip.width - width) / 2))
                y: blip.y < 24 ? blip.height + 3 : -height - 3
                width: caption.implicitWidth + 12
                height: caption.implicitHeight + 4
                color: root.skin.ink

                KitLabel {
                    id: caption
                    anchors.centerIn: parent
                    font.pixelSize: 11
                    font.weight: Font.Bold
                    color: root.skin.facing(root.skin.ink)
                    text: blip.modelData.name
                }
            }
        }
    }

    Slab {
        x: root.footX - width / 2
        y: root.footY - height / 2
        width: 34
        height: 34
        raised: false
        color: root.skin.glow

        KitIcon {
            anchors.centerIn: parent
            name: root.origin
            iconSize: 20
            color: root.skin.facing(root.skin.glow)
        }
    }
}
