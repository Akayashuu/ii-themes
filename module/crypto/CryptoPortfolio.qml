import QtQuick
import QtQuick.Layouts
import qs.modules.kit.core
import qs.services

KitBox {
    id: root
    readonly property var holdings: Crypto.portfolio

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        KitLabel {
            Layout.fillWidth: true
            caps: true
            font.pixelSize: 10
            text: Translation.tr("Portfolio")
        }
        KitLabel {
            font.pixelSize: 16
            font.weight: Font.DemiBold
            text: root.holdings?.total ?? ""
        }
        KitLabel {
            font.pixelSize: 12
            color: root.holdings?.positive ?? true ? Style.positive : Style.alert
            text: `${root.holdings?.change_24h ?? ""} ${root.holdings?.change_24h_pct ?? ""}`
        }
    }

    Repeater {
        model: root.holdings?.positions ?? []
        delegate: RowLayout {
            id: row
            required property var modelData
            Layout.fillWidth: true
            spacing: 8

            KitLabel {
                Layout.preferredWidth: 36
                text: row.modelData.symbol
            }
            GaugeBar {
                Layout.fillWidth: true
                ratio: row.modelData.share ?? 0
                fillColor: row.modelData.color
            }
            KitLabel {
                Layout.preferredWidth: 88
                horizontalAlignment: Text.AlignRight
                elide: Text.ElideRight
                font.pixelSize: 12
                color: Style.muted
                text: row.modelData.quantity
            }
            KitLabel {
                Layout.preferredWidth: 72
                horizontalAlignment: Text.AlignRight
                font.pixelSize: 12
                text: row.modelData.value
            }
        }
    }
}
