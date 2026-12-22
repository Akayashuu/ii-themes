import QtQuick
import qs.modules.kit.core

Item {
    id: root
    default property alias content: column.data
    property alias spacing: column.spacing
    property int padding: 7

    anchors.horizontalCenter: parent?.horizontalCenter
    width: (parent?.width ?? 0) - 8
    implicitHeight: column.implicitHeight + padding * 2
    visible: column.implicitHeight > 0

    Column {
        id: column
        y: root.padding
        width: parent.width
    }
}
