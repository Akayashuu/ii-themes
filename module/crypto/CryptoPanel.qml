import QtQuick
import QtQuick.Layouts
import qs.modules.kit.core
import qs.services

KitPanel {
    id: root
    readonly property var alertIcons: ({ below: "trending_down", above: "trending_up" })
    readonly property var reading: ({
        headline: Crypto.splitPrice(Crypto.price),
        caption: Crypto.active?.name ?? Crypto.symbol,
        dimmed: Crypto.stale,
        warning: false
    })

    implicitWidth: 410
    implicitHeight: content.implicitHeight

    ColumnLayout {
        id: content
        anchors.fill: parent
        spacing: 0

        ColumnLayout {
            Layout.fillWidth: true
            Layout.margins: 14
            Layout.bottomMargin: 12
            spacing: 12

            RowLayout {
                Layout.fillWidth: true

                KitPill {
                    KitIcon {
                        color: Crypto.stale ? Style.muted : Style.accent
                        name: Crypto.stale ? "cloud_off" : Crypto.loading ? "sync" : "monitoring"
                    }
                    KitLabel {
                        font.weight: Font.Medium
                        color: Crypto.stale ? Style.muted : Style.text
                        text: Crypto.stale ? Translation.tr("Offline cache") : Translation.tr("Crypto")
                    }
                }
                Item {
                    Layout.fillWidth: true
                }
                KitIcon {
                    visible: Crypto.trend === "up" || Crypto.trend === "down"
                    color: Style.trendColor(Crypto.trend)
                    name: Crypto.icon(Crypto.trend)
                }
                KitLabel {
                    font.weight: Font.DemiBold
                    color: Style.trendColor(Crypto.trend)
                    text: Crypto.percent
                }
            }

            KitScene {
                module: "crypto"
                vitals: Crypto.vitals
            }

            RowLayout {
                Layout.fillWidth: true
                visible: !Crypto.loading
                spacing: 16

                KitHero {
                    Layout.fillWidth: false
                    reading: root.reading
                }
                CryptoSparkline {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    series: Crypto.series
                    stroke: Style.trendColor(Crypto.trend)
                    stepped: Style.pixelated
                }
            }

            CryptoCoins {
                Layout.fillWidth: true
                visible: Crypto.coins.length > 0
            }

            CryptoPortfolio {
                Layout.fillWidth: true
                visible: Crypto.portfolio !== null
            }

            Repeater {
                model: Crypto.alerts
                delegate: RowLayout {
                    id: warning
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: 7

                    KitIcon {
                        color: Style.alert
                        name: root.alertIcons[warning.modelData.kind] ?? "bolt"
                    }
                    KitLabel {
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        font.pixelSize: 12
                        color: Style.alert
                        text: warning.modelData.title
                    }
                }
            }
        }

        KitFooter {
            Layout.fillWidth: true
            hint: Translation.tr("Scroll: next coin")
            aside: Translation.tr("Right click: chart →")
        }
    }
}
