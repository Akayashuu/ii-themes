import QtQuick
import qs.modules.common
import qs.modules.kit.core

BarBody {
    id: root
    required property list<var> clusters
    required property int aisle
    readonly property bool vertical: Style.vertical
    readonly property real edge: vertical ? height : width

    BarScenery {
        anchors.fill: parent
        clusters: root.clusters
        aisle: root.aisle
    }
    Repeater {
        model: root.clusters.length
        delegate: BarVeil {
            required property int index
            readonly property real from: index === 0 ? 0 : root.clusters[index].from - root.aisle
            readonly property real to: index === root.clusters.length - 1 ? root.edge : root.clusters[index].to + root.aisle
            x: root.vertical ? 0 : from
            y: root.vertical ? from : 0
            width: root.vertical ? root.width : to - from
            height: root.vertical ? to - from : root.height
            across: !root.vertical
            above: index > 0
            below: index < root.clusters.length - 1
        }
    }
    Rectangle {
        readonly property bool opposite: Config.options.bar.bottom
        x: root.vertical && !opposite ? parent.width - 1 : 0
        y: root.vertical || opposite ? 0 : parent.height - 1
        visible: !root.floating
        width: root.vertical ? 1 : parent.width
        height: root.vertical ? parent.height : 1
        color: Qt.alpha(Style.skin.ink, 0.12)
    }
}
