import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property var keys
    required property size span
    required property var lit
    required property var known
    readonly property int unit: Math.floor(Math.min(width / span.width, height / span.height))
    readonly property var shining: lit.map(name => keys.findIndex(key => key.names.includes(name))).filter(rank => rank >= 0)
    readonly property var stars: keys.map((key, rank) => ({
        x: Math.round((key.x + key.breadth / 2 + (sky.scatter(rank) - 0.5) * 0.3) * unit),
        y: Math.round((key.y + 0.34 + (sky.scatter(rank + 90) - 0.5) * 0.24) * unit),
        label: key.label,
        lit: shining.includes(rank),
        known: key.names.some(name => known.includes(name))
    }))
    readonly property var chain: shining.map(rank => stars[rank])

    Item {
        anchors.centerIn: parent
        width: root.span.width * root.unit
        height: root.span.height * root.unit

        PixelScene {
            id: sky
            anchors.fill: parent
            pixelSize: 2
            interval: 160
            cue: `${root.lit.join()}/${root.unit}`
            vitals: ({ awake: true, asleep: false, level: 1, agitation: 0, stormy: false })

            function paintStar(context, star, rank) {
                const x = Math.round(star.x / pixelSize);
                const y = Math.round(star.y / pixelSize);
                const twinkling = (time + rank * 7) % 40 < 3;
                const reach = star.lit ? twinkling ? 6 : 5 : star.known && twinkling ? 2 : star.known ? 1 : 0;
                const ink = star.lit ? Style.skin.glow : Qt.alpha(Style.skin.ink, star.known ? 0.75 : 0.28);
                paintBlock(context, x - reach, y, reach * 2 + 1, 1, ink);
                paintBlock(context, x, y - reach, 1, reach * 2 + 1, ink);
                if (star.lit)
                    paintBlock(context, x - 2, y - 2, 5, 5, ink);
            }

            function paintLink(context, from, to) {
                const steps = Math.ceil(Math.hypot(to.x - from.x, to.y - from.y) / (pixelSize * 3));
                for (let step = 1; step < steps; step++) {
                    const way = step / steps;
                    const comet = (time * 2) % (steps + 12) - step;
                    paintBlock(context, (from.x + (to.x - from.x) * way) / pixelSize, (from.y + (to.y - from.y) * way) / pixelSize, 1, 1, Qt.alpha(Style.skin.glow, comet >= 0 && comet < 5 ? 1 : 0.45));
                }
            }

            onDrawn: context => {
                paintStars(context, 90, 11);
                root.chain.slice(1).forEach((star, rank) => paintLink(context, root.chain[rank], star));
                root.stars.forEach((star, rank) => paintStar(context, star, rank));
            }
        }

        Repeater {
            model: root.stars
            delegate: KitLabel {
                required property var modelData
                x: modelData.x - width / 2
                y: modelData.y + (modelData.lit ? 13 : 7)
                font.pixelSize: Math.max(9, Math.round(root.unit * (modelData.lit ? 0.32 : 0.26)))
                font.weight: modelData.lit ? Font.Bold : Font.Medium
                color: modelData.lit ? Style.skin.glow : Style.skin.ink
                opacity: modelData.lit ? 1 : modelData.known ? 0.8 : 0.32
                text: modelData.label
            }
        }
    }
}
