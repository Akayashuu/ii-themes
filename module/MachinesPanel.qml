import QtQuick
import QtQuick.Layouts
import qs.modules.common

Rectangle {
    id: root
    property bool active: false
    readonly property bool stacked: MachineSettings.values.layout === "rows"
    readonly property int cardWidth: 270
    readonly property int gutter: 16

    implicitWidth: content.implicitWidth + gutter * 2
    implicitHeight: content.implicitHeight + gutter * 2
    radius: MachineSettings.ascii ? 0 : Appearance.rounding.small
    color: MachineSettings.card
    border.width: 1
    border.color: MachineSettings.line

    Component.onCompleted: MachineSettings.drawSurprise()

    ColumnLayout {
        id: content
        anchors.centerIn: parent
        spacing: root.gutter

        MachineLabel {
            visible: MachineSettings.invalid
            color: MachineSettings.alert
            text: "config.json invalide, réglages précédents conservés"
        }

        GridLayout {
            flow: root.stacked ? GridLayout.TopToBottom : GridLayout.LeftToRight
            rows: root.stacked ? -1 : 1
            columns: root.stacked ? 1 : -1
            rowSpacing: root.gutter
            columnSpacing: root.gutter

            Repeater {
                model: MachineSettings.values.machines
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
                        color: MachineSettings.line
                    }
                    MachineCard {
                        Layout.preferredWidth: root.cardWidth
                        Layout.alignment: Qt.AlignTop
                        machine: slot.modelData
                        active: root.active
                    }
                }
            }
        }
    }
}
