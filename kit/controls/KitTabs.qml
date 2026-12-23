import QtQuick

Item {
    id: root
    required property var tabs
    property int current: 0
    property bool vertical: false

    signal picked(int index)

    implicitWidth: grid.implicitWidth
    implicitHeight: grid.implicitHeight

    Grid {
        id: grid
        anchors.centerIn: parent
        columns: root.vertical ? 1 : root.tabs.length
        spacing: 6

        Repeater {
            model: root.tabs
            delegate: KitButton {
                required property int index
                required property var modelData

                icon: modelData.icon
                text: root.vertical ? "" : modelData.name
                hint: root.vertical ? modelData.name : ""
                lit: index === root.current
                quiet: true
                onClicked: root.picked(index)
            }
        }
    }

    WheelHandler {
        onWheel: event => {
            const next = root.current + (event.angleDelta.y < 0 ? 1 : -1);
            if (next >= 0 && next < root.tabs.length)
                root.picked(next);
        }
    }
}
