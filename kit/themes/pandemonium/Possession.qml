import QtQuick
import qs.modules.kit.core
import qs.modules.kit.notices

Item {
    id: root
    required property var vitals
    required property string picture
    required property string icon
    required property string summary
    required property var blaze
    property int beat: 0
    readonly property real tremor: beat < 14 ? 2 * Math.sin(beat * 2.3) * (1 - beat / 14) : 0

    implicitWidth: 86
    implicitHeight: 86
    clip: true

    Beat {
        running: root.visible
        interval: 90
        onTriggered: root.beat++
    }

    Inferno {
        anchors.fill: parent
        blaze: root.blaze
        grain: 2
        beat: root.beat
        shore: 66
        heat: root.vitals.stormy ? 1 : 0.4
    }

    PixelSprite {
        anchors.horizontalCenter: sign.horizontalCenter
        anchors.bottom: sign.top
        anchors.bottomMargin: -6
        pixelSize: 2
        frames: [[
            "..#..............#..",
            ".##..............##.",
            ".##..............##.",
            "###..............###",
            "####............####",
            ".####..........####.",
            "..####........####..",
            "...###........###..."
        ]]
        color: root.blaze[4]
        highlight: root.blaze[5]
    }

    NoticeIcon {
        id: sign
        x: Math.round((parent.width - width) / 2 + root.tremor)
        y: Math.round(30 + 2 * Math.sin(root.beat * 0.12))
        width: 34
        height: 34
        picture: root.picture
        icon: root.icon
        summary: root.summary
    }

    PixelScene {
        width: parent.width
        height: 26
        y: parent.height - height
        pixelSize: 2
        vitals: root.vitals
        onDrawn: context => {
            for (let x = 0; x < columns; x++) {
                const lick = 0.5 + 0.28 * Math.sin(x * 0.55 + time * 0.5) + 0.22 * Math.sin(x * 1.3 - time * 0.8);
                const tall = Math.round(2 + lick * (rows - 3));
                for (let y = 0; y < tall; y++)
                    paintPixels(context, x, rows - 1 - y, 1, root.blaze[Math.max(2, 5 - Math.floor(y / tall * 3.6 + dither(x, y) * 0.8))]);
            }
        }
    }
}
