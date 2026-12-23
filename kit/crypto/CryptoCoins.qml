import QtQuick
import QtQuick.Layouts
import qs.modules.kit.core

KitBox {
    id: root

    RowLayout {
        Layout.fillWidth: true

        KitLabel {
            Layout.fillWidth: true
            caps: true
            font.pixelSize: 10
            text: Lang.tr("Watched")
        }
        CryptoCells {
            labels: Crypto.periods
        }
    }

    Repeater {
        model: Crypto.coins
        delegate: RowLayout {
            id: row
            required property var modelData
            readonly property int weight: modelData.active ? Font.DemiBold : Font.Normal
            Layout.fillWidth: true
            spacing: 8

            CryptoCoinIcon {
                coin: row.modelData
                size: 18
            }
            KitLabel {
                Layout.preferredWidth: 36
                font.weight: row.weight
                color: row.modelData.active ? Style.accent : Style.text
                text: row.modelData.symbol
            }
            CryptoSparkline {
                Layout.fillWidth: true
                implicitWidth: 44
                implicitHeight: 14
                series: row.modelData.series
                stroke: Style.trendColor(row.modelData.trend)
                thickness: 1.2
                stepped: Style.pixelated
            }
            KitLabel {
                Layout.preferredWidth: 72
                horizontalAlignment: Text.AlignRight
                elide: Text.ElideRight
                font.pixelSize: 12
                font.weight: row.weight
                text: row.modelData.price
            }
            CryptoCells {
                readonly property var changes: [row.modelData.change_1h, row.modelData.change_24h, row.modelData.change_7d]
                labels: changes
                tones: changes.map(label => Crypto.toneOf(label))
            }
        }
    }
}
