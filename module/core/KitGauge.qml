import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: root
    required property var reading
    property bool caps: true
    spacing: 6

    RowLayout {
        Layout.fillWidth: true
        spacing: 7

        KitIcon {
            iconSize: 14
            color: root.reading.warning ? Style.alert : Style.muted
            name: root.reading.warning ? "warning" : root.reading.icon
        }
        KitLabel {
            Layout.fillWidth: true
            caps: root.caps
            elide: Text.ElideMiddle
            text: root.reading.label
        }
        KitLabel {
            font.pixelSize: 12
            font.weight: Font.DemiBold
            color: root.reading.warning ? Style.alert : Style.text
            text: root.reading.summary
        }
    }

    GaugeBar {
        Layout.fillWidth: true
        ratio: root.reading.ratio
        fillColor: root.reading.warning ? Style.alert : Style.neutral
    }
}
