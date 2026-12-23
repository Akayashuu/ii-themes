import QtQuick
import qs.modules.kit.core

Grid {
    id: root
    property real from: 0
    readonly property bool vertical: Style.vertical
    readonly property real span: vertical ? implicitHeight : implicitWidth
    readonly property real to: from + span

    x: vertical ? 0 : from
    y: vertical ? from : 0
    width: vertical ? parent.width : implicitWidth
    height: vertical ? implicitHeight : parent.height
    rows: vertical ? -1 : 1
    columns: vertical ? 1 : -1
}
