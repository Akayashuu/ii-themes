import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: root
    required property var reading
    spacing: 3

    RowLayout {
        spacing: 6

        MachineLabel {
            font.pixelSize: 38
            font.weight: Font.DemiBold
            font.letterSpacing: -0.8
            text: root.reading.headline.value
        }
        MachineLabel {
            Layout.alignment: Qt.AlignBottom
            Layout.bottomMargin: 7
            font.pixelSize: 16
            font.weight: Font.Medium
            color: MachineSettings.muted
            text: root.reading.headline.unit
        }
    }

    MachineLabel {
        font.pixelSize: 14
        font.weight: Font.Medium
        text: root.reading.caption
    }

    GaugeBar {
        Layout.fillWidth: true
        Layout.topMargin: 9
        ratio: root.reading.ratio
        fillColor: root.reading.warning ? MachineSettings.alert : MachineSettings.accent
    }

    MachineLabel {
        Layout.fillWidth: true
        Layout.topMargin: 3
        visible: text !== ""
        elide: Text.ElideRight
        font.pixelSize: 12
        color: root.reading.warning ? MachineSettings.alert : MachineSettings.muted
        text: root.reading.details
    }
}
