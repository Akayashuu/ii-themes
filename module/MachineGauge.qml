import QtQuick
import QtQuick.Layouts
import qs.modules.common.widgets

ColumnLayout {
    id: root
    required property var reading
    property bool caps: true
    spacing: 6

    RowLayout {
        Layout.fillWidth: true
        spacing: 7

        MaterialSymbol {
            iconSize: 14
            fill: 1
            color: root.reading.warning ? MachineSettings.alert : MachineSettings.muted
            text: root.reading.warning ? "warning" : root.reading.icon
        }
        MachineLabel {
            Layout.fillWidth: true
            caps: root.caps
            elide: Text.ElideMiddle
            text: root.reading.label
        }
        MachineLabel {
            font.pixelSize: 12
            font.weight: Font.DemiBold
            color: root.reading.warning ? MachineSettings.alert : MachineSettings.text
            text: root.reading.summary
        }
    }

    GaugeBar {
        Layout.fillWidth: true
        ratio: root.reading.ratio
        fillColor: root.reading.warning ? MachineSettings.alert : MachineSettings.neutral
    }
}
