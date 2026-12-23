import QtQuick
import qs.modules.kit.core
import qs.modules.kit.crypto
import qs.modules.kit.themes.gpt

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            antialiasing: true
            smooth: true
            onDrawn: context => {
                context.lineWidth = 3;
                for (let index = 0; index < 6; index++) {
                    const angle = index * Math.PI / 3 + time * 0.03;
                    context.fillStyle = index % 2 ? "#19c37d" : "#12a267";
                    context.beginPath();
                    context.arc(22 + 8 * Math.cos(angle), 18 + 8 * Math.sin(angle), 9, 0, Math.PI * 2);
                    context.fill();
                }
                context.fillStyle = "#0f8a58";
                context.beginPath();
                context.arc(22, 18, 12, 0, Math.PI * 2);
                context.fill();
                engrave(context, "#ffffff");
            }
        }
    }

    Override {
        slot: "crypto.popup"

        Panorama {
            id: broker
            readonly property var holdings: Crypto.portfolio
            implicitWidth: 420
            implicitHeight: talk.implicitHeight + 32 + 88
            radius: 20
            vitals: Crypto.vitals
            relief: Crypto.series.length > 1 ? Crypto.series : [Crypto.vitals.level]
            module: "crypto"

            Column {
                id: talk
                x: 16
                y: 16
                width: parent.width - 32
                spacing: 13

                Banner {
                    name: Style.skin.words.crypto
                    model: "o1 Hodl"
                    status: Crypto.stale ? Lang.tr("Offline") : Lang.tr("24 h")
                }
                Question {
                    text: Lang.tr("How much is %1 worth?", Crypto.active?.name ?? Crypto.symbol)
                }
                Answer {
                    idle: Crypto.stale
                    Item {
                        width: parent.width
                        height: price.height
                        Statement {
                            id: price
                            ink: Crypto.stale ? Style.muted : Style.text
                            text: Crypto.loading ? "…" : Crypto.price
                            remark: !Crypto.quoted ? Lang.tr("Let me check.") : Crypto.change < 0 ? Lang.tr("It is down over 24 h, breathe.") : Lang.tr("It is climbing over 24 h, relax.")
                        }
                        KitLabel {
                            anchors.right: parent.right
                            y: 12
                            font.pixelSize: 20
                            font.weight: Font.DemiBold
                            color: Style.trendColor(Crypto.trend)
                            text: Crypto.percent
                        }
                    }
                    Rectangle {
                        visible: Crypto.series.length > 1
                        width: parent.width
                        height: 84
                        radius: 14
                        color: Style.skin.plate
                        border.width: 1
                        border.color: Style.skin.edge
                        CryptoSparkline {
                            anchors.fill: parent
                            anchors.margins: 12
                            series: Crypto.series
                            stroke: Style.trendColor(Crypto.trend)
                            thickness: 2
                        }
                    }
                    Repeater {
                        model: Crypto.alerts
                        delegate: KitLabel {
                            required property var modelData
                            width: parent.width
                            elide: Text.ElideRight
                            color: Style.alert
                            text: `${modelData.kind === "below" ? "▼" : "▲"} ${modelData.title}`
                        }
                    }
                }
                Question {
                    visible: Crypto.coins.length > 0
                    text: Lang.tr("And the others?")
                }
                Answer {
                    visible: Crypto.coins.length > 0
                    idle: Crypto.stale
                    CryptoCells {
                        anchors.right: parent.right
                        labels: Crypto.periods
                    }
                    Repeater {
                        model: Crypto.coins
                        delegate: Item {
                            id: quote
                            required property var modelData
                            width: parent.width
                            height: 20
                            CryptoCoinIcon {
                                coin: quote.modelData
                                size: 20
                            }
                            KitLabel {
                                x: 30
                                anchors.verticalCenter: parent.verticalCenter
                                font.weight: Font.DemiBold
                                color: quote.modelData.active ? Style.accent : Style.text
                                text: quote.modelData.symbol
                            }
                            KitLabel {
                                anchors.right: changes.left
                                anchors.verticalCenter: parent.verticalCenter
                                text: quote.modelData.price
                            }
                            CryptoCells {
                                id: changes
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                labels: Crypto.changesOf(quote.modelData)
                                tones: labels.map(label => Crypto.toneOf(label))
                            }
                        }
                    }
                }
                Question {
                    visible: broker.holdings !== null
                    text: Lang.tr("And how much am I worth?")
                }
                Answer {
                    visible: broker.holdings !== null
                    Statement {
                        text: broker.holdings?.total ?? ""
                        remark: Lang.tr("%1 %2 over 24 h", broker.holdings?.change_24h ?? "", broker.holdings?.change_24h_pct ?? "")
                    }
                    Repeater {
                        model: broker.holdings?.positions ?? []
                        delegate: Bullet {
                            required property var modelData
                            label: `${modelData.symbol}  ${modelData.quantity}`
                            value: modelData.value
                            ratio: modelData.share ?? 0
                            ink: modelData.color
                        }
                    }
                }
            }
            Composer {
                hint: Lang.tr("Wheel: next")
                action: Lang.tr("Right click: chart")
                idle: Crypto.stale
            }
        }
    }
}
