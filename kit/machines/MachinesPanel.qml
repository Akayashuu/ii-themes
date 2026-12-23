import QtQuick
import QtQuick.Layouts
import qs.modules.kit.core

KitPanel {
    id: root
    property bool active: true
    readonly property bool stacked: Settings.values.layout === "rows"
    readonly property int cardWidth: 270
    readonly property int gutter: 16

    implicitWidth: content.implicitWidth + gutter * 2
    implicitHeight: content.implicitHeight + gutter * 2

    ColumnLayout {
        id: content
        anchors.centerIn: parent
        spacing: root.gutter

        KitLabel {
            visible: Settings.invalid
            color: Style.alert
            text: Lang.tr("config.json is invalid, previous settings kept")
        }

        GridLayout {
            flow: root.stacked ? GridLayout.TopToBottom : GridLayout.LeftToRight
            rows: root.stacked ? -1 : 1
            columns: root.stacked ? 1 : -1
            rowSpacing: root.gutter
            columnSpacing: root.gutter

            Repeater {
                model: Settings.values.machines
                delegate: GridLayout {
                    id: slot
                    required property var modelData
                    required property int index
                    Layout.alignment: Qt.AlignTop
                    Layout.fillHeight: true
                    columns: root.stacked ? 1 : 2
                    rowSpacing: root.gutter
                    columnSpacing: root.gutter

                    Rectangle {
                        visible: slot.index > 0
                        Layout.fillWidth: root.stacked
                        Layout.fillHeight: !root.stacked
                        implicitWidth: 1
                        implicitHeight: 1
                        color: Style.line
                    }
                    Slot {
                        Layout.preferredWidth: root.cardWidth
                        Layout.alignment: Qt.AlignTop
                        name: "machines.card"
                        fallback: machineCard
                        given: ({ machine: slot.modelData, active: root.active })
                    }
                }
            }
        }
    }

    Component {
        id: machineCard
        MachineCard {}
    }
}
