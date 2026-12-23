import QtQuick
import qs.modules.kit.core

Item {
    id: root
    implicitWidth: greeting.implicitWidth
    implicitHeight: greeting.implicitHeight

    KitLabel {
        id: greeting
        anchors.centerIn: parent
        color: Style.barInk
        text: Settings.option("@name@", "greeting") || "@name@"
    }
}
