import QtQuick
import qs.modules.common
import qs.modules.kit.core
import qs.modules.kit.crypto
import qs.modules.kit.themes.shell

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            antialiasing: true
            smooth: true
            onDrawn: context => {
                const petals = 8;
                context.beginPath();
                for (let step = 0; step <= 96; step++) {
                    const angle = step / 96 * Math.PI * 2;
                    const reach = 15.4 + 1.6 * Math.cos(angle * petals + time * 0.05);
                    context.lineTo(centre * pixelSize + reach * Math.cos(angle), middle * pixelSize + reach * Math.sin(angle));
                }
                context.closePath();
                context.fillStyle = tone;
                context.fill();
                engrave(context, ground);
            }
        }
    }

    Override {
        slot: "crypto.popup"

        Panorama {
            id: market
            readonly property var headline: Crypto.splitPrice(Crypto.price)
            implicitWidth: 420
            implicitHeight: ledger.y + ledger.implicitHeight + 14
            radius: Appearance.rounding.normal
            vitals: Crypto.vitals
            module: "crypto"
            relief: Crypto.series.length > 1 ? Crypto.series.map(value => 0.05 + 0.8 * value) : [Crypto.vitals.level]

            CryptoCoinIcon {
                x: 18
                y: 17
                visible: Crypto.active !== null
                coin: Crypto.active ?? ({})
                size: 24
            }
            KitLabel {
                x: Crypto.active ? 52 : 18
                y: 18
                font.pixelSize: 17
                font.weight: Font.Medium
                text: Crypto.active?.name ?? Crypto.symbol
            }
            KitLabel {
                anchors.right: parent.right
                anchors.rightMargin: 18
                y: 21
                font.pixelSize: 13
                color: Style.muted
                text: Crypto.stale ? Lang.tr("Offline") : Style.skin.word("crypto", "")
            }
            Row {
                x: 18
                y: 48
                visible: !Crypto.loading
                spacing: 6

                KitLabel {
                    id: price
                    font.pixelSize: 36
                    font.weight: Font.Medium
                    color: Crypto.stale ? Style.muted : Style.text
                    text: market.headline.value
                }
                KitLabel {
                    anchors.baseline: price.baseline
                    font.pixelSize: 18
                    color: Style.muted
                    text: market.headline.unit
                }
            }
            Rectangle {
                anchors.right: parent.right
                anchors.rightMargin: 18
                y: 54
                visible: !Crypto.loading
                width: move.width + 24
                height: 32
                radius: 16
                color: Qt.alpha(Style.trendColor(Crypto.trend), 0.18)

                KitLabel {
                    id: move
                    anchors.centerIn: parent
                    font.pixelSize: 15
                    font.weight: Font.Medium
                    color: Style.trendColor(Crypto.trend)
                    text: Crypto.percent
                }
            }

            Column {
                id: ledger
                x: 16
                y: 226
                width: parent.width - 32
                spacing: 8

                Repeater {
                    model: Crypto.alerts
                    delegate: Card {
                        id: warning
                        required property var modelData
                        width: ledger.width
                        color: Appearance.m3colors.m3errorContainer

                        KitLabel {
                            width: parent.width
                            elide: Text.ElideRight
                            font.pixelSize: 13
                            color: Appearance.m3colors.m3onErrorContainer
                            text: warning.modelData.title
                        }
                    }
                }

                Card {
                    visible: Crypto.coins.length > 0
                    width: parent.width
                    spacing: 8

                    Item {
                        width: parent.width
                        height: 16

                        KitLabel {
                            font.pixelSize: 12
                            color: Style.muted
                            text: Style.skin.word("coins", "")
                        }
                        CryptoCells {
                            anchors.right: parent.right
                            labels: Crypto.periods
                            tones: labels.map(() => Style.muted)
                        }
                    }
                    Repeater {
                        model: Crypto.coins
                        delegate: Item {
                            id: coin
                            required property var modelData
                            readonly property int weight: modelData.active ? Font.DemiBold : Font.Normal
                            width: parent.width
                            height: 22

                            CryptoCoinIcon {
                                anchors.verticalCenter: parent.verticalCenter
                                coin: coin.modelData
                                size: 20
                            }
                            KitLabel {
                                x: 28
                                anchors.verticalCenter: parent.verticalCenter
                                font.weight: coin.weight
                                color: coin.modelData.active ? Style.accent : Style.text
                                text: coin.modelData.symbol
                            }
                            CryptoSparkline {
                                x: 72
                                y: 3
                                width: 60
                                height: 16
                                series: coin.modelData.series
                                stroke: Crypto.toneOf(coin.modelData.change_24h)
                                thickness: 1.6
                            }
                            KitLabel {
                                anchors.right: changes.left
                                anchors.verticalCenter: parent.verticalCenter
                                font.pixelSize: 13
                                font.weight: coin.weight
                                text: coin.modelData.price
                            }
                            CryptoCells {
                                id: changes
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                labels: Crypto.changesOf(coin.modelData)
                                tones: labels.map(label => Crypto.toneOf(label))
                            }
                        }
                    }
                }

                Card {
                    id: vault
                    readonly property var holdings: Crypto.portfolio
                    visible: holdings !== null
                    width: parent.width

                    Item {
                        width: parent.width
                        height: 26

                        KitLabel {
                            font.pixelSize: 20
                            font.weight: Font.Medium
                            text: vault.holdings?.total ?? ""
                        }
                        KitLabel {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            font.pixelSize: 13
                            color: Crypto.toneOf(vault.holdings?.change_24h_pct ?? "")
                            text: `${vault.holdings?.change_24h ?? ""} ${vault.holdings?.change_24h_pct ?? ""}`
                        }
                    }
                    Repeater {
                        model: vault.holdings?.positions ?? []
                        delegate: Shelf {
                            required property var modelData
                            width: parent.width
                            height: 28
                            color: Style.inset
                            fill: Qt.alpha(modelData.color, 0.4)
                            ratio: modelData.share ?? 0
                            label: `${modelData.symbol}  ${modelData.quantity ?? ""}`
                            figure: modelData.value ?? ""
                        }
                    }
                }

                Footer {
                    width: parent.width
                    hint: Lang.tr("Wheel: next")
                    action: Lang.tr("Right click: chart →")
                }
            }
        }
    }
}
