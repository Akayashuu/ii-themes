import QtQuick
import qs.modules.ii.cheatsheet

Item {
    id: root

    CheatsheetPeriodicTable {
        anchors.centerIn: parent
        scale: Math.min(1, root.width / implicitWidth, root.height / implicitHeight)
    }
}
