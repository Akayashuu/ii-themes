import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property var vitals
    required property real ground
    readonly property bool speaking: vitals.agitation > 0.5
    readonly property int grain: 3
    property int beat: 0

    Timer {
        running: root.visible && root.speaking && Style.animated
        repeat: true
        interval: 260
        onTriggered: root.beat++
    }

    PixelSprite {
        id: bubble
        visible: root.speaking
        x: 18
        y: 84
        pixelSize: root.grain
        inks: ({ "e": Style.skin.edge, "p": Style.barGround })
        frames: [[
            ".eeeeeeeeeeeee.",
            "epppppppppppppe",
            "epppppppppppppe",
            "epppppppppppppe",
            "epppppppppppppe",
            "epppppppppppppe",
            ".eeppeeeeeeeee.",
            "..epe..........",
            "..ee..........."
        ]]

        Repeater {
            model: 3
            delegate: Rectangle {
                required property int index
                x: (3 + index * 4) * root.grain
                y: (root.beat % 3 === index ? 2 : 3) * root.grain
                width: root.grain * 2
                height: width
                color: root.beat % 3 === index ? Style.skin.glow : Style.skin.dim
            }
        }
    }
}
