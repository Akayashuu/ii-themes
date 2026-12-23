import QtQuick

Item {
    id: root
    required property var tabs
    property int current: 0

    signal picked(int index)

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6

        Repeater {
            model: root.tabs
            delegate: KitButton {
                required property int index
                required property var modelData

                icon: modelData.icon
                text: modelData.name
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
