import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: root
    required property var reading
    spacing: 3
    readonly property color tone: reading.warning ? Style.alert : reading.dimmed ? Style.muted : Style.text

    RowLayout {
        spacing: 6

        PixelSprite {
            visible: Style.pixelated
            Layout.topMargin: 2
            Layout.bottomMargin: 5
            pixelSize: 5
            frames: [PixelArt.compose(root.reading.headline.value)]
            color: root.tone
        }
        KitLabel {
            visible: !Style.pixelated
            font.pixelSize: 38
            font.weight: Font.DemiBold
            font.letterSpacing: -0.8
            color: root.reading.dimmed ? Style.muted : Style.text
            text: root.reading.headline.value
        }
        KitLabel {
            Layout.alignment: Qt.AlignBottom
            Layout.bottomMargin: Style.pixelated ? 1 : 7
            font.pixelSize: 16
            font.weight: Font.Medium
            color: Style.muted
            text: root.reading.headline.unit ?? ""
        }
    }

    KitLabel {
        Layout.fillWidth: true
        elide: Text.ElideRight
        font.pixelSize: 14
        font.weight: Font.Medium
        text: root.reading.caption
    }

    GaugeBar {
        Layout.fillWidth: true
        Layout.topMargin: 9
        visible: root.reading.ratio !== undefined
        ratio: root.reading.ratio ?? 0
        fillColor: root.reading.warning ? Style.alert : Style.accent
    }

    KitLabel {
        Layout.fillWidth: true
        Layout.topMargin: 3
        visible: text !== ""
        elide: Text.ElideRight
        font.pixelSize: 12
        color: root.reading.warning ? Style.alert : Style.muted
        text: root.reading.details ?? ""
    }
}
