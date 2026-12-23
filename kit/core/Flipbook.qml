import QtQuick

Item {
    id: root
    property int pixelSize: 2
    property int poses: 1
    property int pose: 0
    property var look
    readonly property int pitch: height + pixelSize

    signal drawn(var context, int pose)

    clip: true

    Canvas {
        antialiasing: false
        smooth: false
        y: -root.pose * root.pitch
        width: root.width
        height: root.pitch * root.poses
        readonly property var look: [root.look, root.poses, root.pixelSize]
        onLookChanged: requestPaint()
        onPaint: {
            const context = getContext("2d");
            context.reset();
            for (let pose = 0; pose < root.poses; pose++) {
                context.save();
                context.translate(0, pose * root.pitch);
                root.drawn(context, pose);
                context.restore();
            }
        }
    }
}
