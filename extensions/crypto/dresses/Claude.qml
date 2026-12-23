import QtQuick
import qs.modules.kit.core
import qs.modules.kit.crypto
import qs.modules.kit.overview
import qs.modules.kit.themes.claude

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                const breath = time % 20 < 10 ? 0 : 1;
                paintBlock(context, centre - 1, middle - 8 - breath, 3, 17 + breath * 2, "#d97757");
                paintBlock(context, centre - 8 - breath, middle - 1, 17 + breath * 2, 3, "#d97757");
                for (const [across, down] of [[-1, -1], [1, -1], [-1, 1], [1, 1]]) {
                    for (let step = 4; step <= 6; step++)
                        paintBlock(context, centre + across * step - 1, middle + down * step - 1, 3, 3, "#d97757");
                }
                disc(context, 6, () => "#d97757");
                engrave(context, "#fff5ea");
            }
        }
    }

    Override {
        slot: "crypto.popup"

        Panorama {
            id: market
            readonly property var holdings: Crypto.portfolio
            implicitWidth: 420
            implicitHeight: transcript.implicitHeight + 16 + 122
            radius: 10
            vitals: Crypto.vitals
            module: "crypto"

            Column {
                id: transcript
                x: 16
                y: 16
                width: parent.width - 32
                spacing: 12

                Welcome {
                    name: Crypto.active?.name ?? Crypto.symbol
                    figure: Crypto.loading ? "…" : Crypto.price
                    remark: Crypto.stale ? Lang.tr("Offline") : Style.skin.words.crypto
                    resting: Crypto.stale
                    poses: Crypto.stale ? Style.theme.critterFrames.slice(2) : Style.theme.critterFrames.slice(0, 2)
                    KitLabel {
                        anchors.right: parent.right
                        anchors.rightMargin: 14
                        y: 39
                        font.pixelSize: 17
                        font.weight: Font.Bold
                        color: Style.trendColor(Crypto.trend)
                        text: Crypto.percent
                    }
                }
                Request {
                    text: Lang.tr("> do I sell or do I hold?")
                }
                Repeater {
                    model: Crypto.alerts
                    delegate: Call {
                        id: warning
                        required property var modelData
                        tool: "Alert"
                        argument: modelData.kind === "below" ? "▼" : "▲"
                        light: Style.alert
                        KitLabel {
                            width: parent.width
                            elide: Text.ElideRight
                            color: Style.alert
                            text: warning.modelData.title
                        }
                    }
                }
                Call {
                    visible: Crypto.series.length > 1
                    tool: "Plot"
                    argument: `${Crypto.symbol}, "${Lang.tr("24 h")}"`
                    light: Style.trendColor(Crypto.trend)
                    CryptoSparkline {
                        width: parent.width
                        height: 60
                        series: Crypto.series
                        stroke: Style.trendColor(Crypto.trend)
                        stepped: true
                    }
                }
                Call {
                    visible: Crypto.coins.length > 0
                    tool: "WebFetch"
                    argument: Crypto.periods.join(", ")
                    Repeater {
                        model: Crypto.coins
                        delegate: Item {
                            id: quote
                            required property var modelData
                            width: parent.width
                            height: 19
                            CryptoCoinIcon {
                                coin: quote.modelData
                                size: 16
                            }
                            KitLabel {
                                x: 24
                                font.weight: quote.modelData.active ? Font.Bold : Font.Normal
                                color: quote.modelData.active ? Style.accent : Style.text
                                text: quote.modelData.symbol
                            }
                            KitLabel {
                                anchors.right: changes.left
                                text: quote.modelData.price
                            }
                            CryptoCells {
                                id: changes
                                anchors.right: parent.right
                                y: 1
                                labels: Crypto.changesOf(quote.modelData)
                                tones: labels.map(label => Crypto.toneOf(label))
                            }
                        }
                    }
                }
                Call {
                    visible: market.holdings !== null
                    tool: "Read"
                    argument: Lang.tr("portfolio.json · %1", market.holdings?.total ?? "")
                    Repeater {
                        model: market.holdings?.positions ?? []
                        delegate: Result {
                            required property var modelData
                            label: modelData.symbol
                            value: `${modelData.quantity}  ${modelData.value}`
                            ratio: modelData.share ?? 0
                            ink: modelData.color
                        }
                    }
                }
                Thinking {
                    beat: market.land?.beat ?? 0
                    broken: Crypto.stale
                    verb: Crypto.stale ? Lang.tr("Connection error") : "Hodling…"
                    aside: Crypto.stale ? "Retrying…" : Lang.tr("(this is not advice)")
                }
            }
            Shortcuts {
                x: 18
                y: parent.height - 28
                width: parent.width - 36
                hint: Lang.tr("Wheel: next")
                action: Lang.tr("Right click: chart →")
            }
        }
    }
}
