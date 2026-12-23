import QtQuick
import qs.modules.kit.core

Item {
    id: root
    readonly property int fringe: 3
    readonly property int grain: 2
    property bool across: false
    property bool above: true
    property bool below: true
    readonly property color ink: Qt.alpha(Style.barGround, 0.86)

    Rectangle {
        anchors.fill: parent
        color: root.ink
    }

    component Fringe: Canvas {
        id: edge
        property bool rising: false
        readonly property color ink: root.ink
        readonly property int length: root.across ? root.height : root.width
        width: root.across ? root.fringe * root.grain : length
        height: root.across ? length : root.fringe * root.grain
        antialiasing: false
        onInkChanged: requestPaint()
        onPaint: {
            const context = getContext("2d");
            context.reset();
            context.fillStyle = ink;
            for (let line = 0; line < root.fringe; line++) {
                const distance = rising ? root.fringe - 1 - line : line;
                const stride = 2 + distance;
                for (let x = line % 2; x * root.grain < length; x += stride)
                    context.fillRect((root.across ? line : x) * root.grain, (root.across ? x : line) * root.grain, root.grain, root.grain);
            }
        }
    }

    Fringe {
        visible: root.above && Style.pixelated
        x: root.across ? -width : 0
        y: root.across ? 0 : -height
        rising: true
    }
    Fringe {
        visible: root.below && Style.pixelated
        x: root.across ? root.width : 0
        y: root.across ? 0 : root.height
    }
}
