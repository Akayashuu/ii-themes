import QtQuick
import qs.modules.kit.core
import qs.modules.kit.crypto
import qs.modules.kit.themes.gemini

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            antialiasing: true
            smooth: true
            onDrawn: context => {
                const sheen = context.createLinearGradient(8, 32, 36, 4);
                Style.theme.spectrum.forEach((ink, index) => sheen.addColorStop(index / 4, ink));
                context.fillStyle = sheen;
                context.beginPath();
                context.arc(22, 18, 17, 0, Math.PI * 2);
                context.fill();
                context.strokeStyle = Qt.alpha("#ffffff", 0.75);
                context.lineWidth = 2;
                context.beginPath();
                context.arc(22, 18, 14, time * 0.09, time * 0.09 + 1.6);
                context.stroke();
                engrave(context, "#ffffff");
            }
        }
    }

    Override {
        slot: "crypto.popup"

        Panorama {
            id: almanac
            readonly property int summits: 20
            readonly property var holdings: Crypto.portfolio
            readonly property var headline: Crypto.splitPrice(Crypto.price)
            implicitWidth: 420
            implicitHeight: tables.y + tables.implicitHeight + 14
            radius: 26
            vitals: Crypto.vitals
            module: "crypto"
            relief: {
                const series = Crypto.series;
                if (series.length < 2)
                    return [Crypto.vitals.level];
                return Array.from({ length: summits }, (unused, index) => 0.05 + 0.8 * series[Math.round(index / (summits - 1) * (series.length - 1))]);
            }

            Masthead {
                title: Crypto.active?.name ?? Crypto.symbol
                status: Crypto.stale ? Lang.tr("Offline") : Style.skin.words.crypto
                starred: Crypto.active === null
                dull: Crypto.stale

                CryptoCoinIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Crypto.active !== null
                    coin: Crypto.active ?? ({})
                    size: 22
                }
            }
            Row {
                x: 18
                y: 48
                spacing: 6
                visible: !Crypto.loading

                Iridescent {
                    id: quotation
                    size: 42
                    inks: Crypto.stale ? Style.theme.ashes : Style.theme.dawn
                    text: almanac.headline.value
                }
                KitLabel {
                    y: quotation.height - height - 5
                    font.pixelSize: 24
                    font.weight: Font.DemiBold
                    color: Crypto.stale ? Style.skin.skyDim : Style.theme.dawn[4]
                    text: almanac.headline.unit
                }
            }
            KitLabel {
                anchors.right: parent.right
                anchors.rightMargin: 20
                y: 58
                font.pixelSize: 24
                font.weight: Font.Bold
                color: Style.trendColor(Crypto.trend)
                text: Crypto.percent
            }

            Column {
                id: tables
                x: 14
                y: Style.skin.clearing + 8
                width: parent.width - 28
                spacing: Style.skin.gap

                Repeater {
                    model: Crypto.alerts
                    delegate: Plate {
                        id: omen
                        required property var modelData
                        width: tables.width
                        hot: true

                        KitLabel {
                            width: parent.width
                            elide: Text.ElideRight
                            font.pixelSize: 12
                            color: Style.alert
                            text: `${omen.modelData.kind === "below" ? "▼" : "▲"} ${omen.modelData.title}`
                        }
                    }
                }
                Plate {
                    visible: Crypto.coins.length > 0
                    width: parent.width
                    title: Style.skin.words.coins

                    Item {
                        width: parent.width
                        height: 1

                        CryptoCells {
                            y: -22
                            anchors.right: parent.right
                            labels: Crypto.periods
                            tones: labels.map(() => Style.skin.dim)
                        }
                    }
                    Repeater {
                        model: Crypto.coins
                        delegate: Item {
                            id: body
                            required property var modelData
                            readonly property int weight: modelData.active ? Font.Bold : Font.Normal
                            width: parent.width
                            height: 24

                            CryptoCoinIcon {
                                anchors.verticalCenter: parent.verticalCenter
                                coin: body.modelData
                                size: 20
                            }
                            KitLabel {
                                x: 30
                                anchors.verticalCenter: parent.verticalCenter
                                font.weight: body.weight
                                color: body.modelData.active ? Style.skin.glow : Style.skin.ink
                                text: body.modelData.symbol
                            }
                            CryptoSparkline {
                                x: 74
                                y: 3
                                width: 64
                                height: 18
                                series: body.modelData.series
                                stroke: Crypto.toneOf(body.modelData.change_24h, Style.skin.dim)
                            }
                            KitLabel {
                                anchors.right: shifts.left
                                anchors.verticalCenter: parent.verticalCenter
                                font.weight: body.weight
                                text: body.modelData.price
                            }
                            CryptoCells {
                                id: shifts
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                labels: Crypto.changesOf(body.modelData)
                                tones: labels.map(label => Crypto.toneOf(label, Style.skin.dim))
                            }
                        }
                    }
                }
                Plate {
                    visible: almanac.holdings !== null
                    width: parent.width
                    title: Style.skin.words.portfolio
                    aside: `${almanac.holdings?.change_24h ?? ""} ${almanac.holdings?.change_24h_pct ?? ""}`

                    Iridescent {
                        size: 24
                        text: almanac.holdings?.total ?? ""
                    }
                    Repeater {
                        model: almanac.holdings?.positions ?? []
                        delegate: Item {
                            id: holding
                            required property var modelData
                            width: parent.width
                            height: 18

                            KitLabel {
                                text: holding.modelData.symbol
                            }
                            Meter {
                                x: 48
                                y: 4
                                width: parent.width - 218
                                ratio: holding.modelData.share ?? 0
                                ink: holding.modelData.color
                            }
                            KitLabel {
                                anchors.right: parent.right
                                anchors.rightMargin: 78
                                font.pixelSize: 12
                                color: Style.skin.dim
                                text: holding.modelData.quantity
                            }
                            KitLabel {
                                anchors.right: parent.right
                                font.pixelSize: 12
                                text: holding.modelData.value
                            }
                        }
                    }
                }
                Composer {
                    hint: Lang.tr("Wheel: next")
                    action: Lang.tr("Right click: chart")
                    dull: Crypto.stale
                }
            }
        }
    }
}
