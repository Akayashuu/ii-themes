import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.core

Column {
    id: root
    required property Track track
    spacing: 5

    KitGrip {
        visible: root.track.timed
        enabled: root.track.seekable
        width: parent.width
        height: 12
        ratio: root.track.ratio
        onMoved: ratio => root.track.seek(ratio)
    }
    Item {
        width: parent.width
        height: elapsed.implicitHeight

        KitLabel {
            id: elapsed
            font.pixelSize: 11
            color: Style.skin.ink
            text: root.track.timed ? root.track.elapsed : Lang.tr("Live")
        }
        KitLabel {
            anchors.right: parent.right
            font.pixelSize: 11
            color: Style.skin.dim
            text: root.track.timed ? root.track.total : ""
        }
    }
}
