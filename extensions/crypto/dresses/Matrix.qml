import QtQuick
import qs.modules.kit.core
import qs.modules.kit.crypto
import qs.modules.kit.themes.matrix

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                disc(context, 8, (distance, angle, x, y) => {
                    if (distance > 7.4)
                        return "#3ddc6a";
                    const fall = wrap(y - time * (0.3 + scatter(x + 20) * 0.5) + scatter(x + 40) * 17, 17) / 17;
                    return over("#3ddc6a", 0.06 + fall * fall * 0.4);
                });
                engrave(context, "#d8ffe2");
            }
        }
    }

    Override {
        slot: "crypto.popup"

        Panorama {
            id: decoder
            readonly property var holdings: Crypto.portfolio
            readonly property var headline: Crypto.splitPrice(Crypto.price)
            implicitWidth: 420
            implicitHeight: shell.y + shell.height + 9
            radius: 6
            vitals: Crypto.vitals
            relief: Crypto.series.length > 1 ? Crypto.series : [Crypto.vitals.level]
            module: "crypto"

            PixelText {
                x: 14
                y: 14
                color: Style.accent
                shade: Style.skin.skyShade
                text: Crypto.active?.name ?? Crypto.symbol
            }
            PixelText {
                anchors.right: parent.right
                anchors.rightMargin: 14
                y: 14
                color: Style.skin.skyDim
                shade: Style.skin.skyShade
                text: Crypto.stale ? Lang.tr("signal lost") : Style.skin.words.crypto
            }
            Row {
                x: 14
                y: 44
                spacing: 9
                visible: !Crypto.loading
                PixelText {
                    pixelSize: 6
                    color: Crypto.stale ? Style.skin.skyDim : Style.skin.sky
                    shade: Style.skin.skyShade
                    text: decoder.headline.value
                }
                PixelText {
                    y: 30
                    color: Style.skin.sky
                    shade: Style.skin.skyShade
                    text: decoder.headline.unit
                }
            }
            PixelText {
                anchors.right: parent.right
                anchors.rightMargin: 14
                y: 56
                pixelSize: 3
                color: Style.trendColor(Crypto.trend)
                shade: Style.skin.skyShade
                text: Crypto.percent.replace("\u2212", "-")
            }

            Console {
                id: shell
                x: 9
                y: Style.skin.clearing
                width: parent.width - 18
                hot: Crypto.alerting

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
                Prompt {
                    visible: Crypto.coins.length > 0
                    host: "nebuchadnezzar"
                    command: Lang.tr("decode --1h --24h --7d")
                }
                Repeater {
                    model: Crypto.coins
                    delegate: Item {
                        id: stream
                        required property var modelData
                        width: parent.width
                        height: 19
                        KitLabel {
                            font.weight: stream.modelData.active ? Font.Bold : Font.Normal
                            color: stream.modelData.active ? "#eafff0" : Style.accent
                            text: `${stream.modelData.active ? ">" : " "} ${stream.modelData.symbol}`
                        }
                        CryptoSparkline {
                            x: 62
                            width: 78
                            height: 16
                            series: stream.modelData.series
                            stroke: Style.trendColor(stream.modelData.trend)
                            stepped: true
                        }
                        KitLabel {
                            anchors.right: changes.left
                            text: stream.modelData.price
                        }
                        CryptoCells {
                            id: changes
                            anchors.right: parent.right
                            y: 1
                            labels: Crypto.changesOf(stream.modelData)
                            tones: labels.map(label => Crypto.toneOf(label))
                        }
                    }
                }
                Prompt {
                    visible: decoder.holdings !== null
                    host: "nebuchadnezzar"
                    command: Lang.tr("cat vault  %1", decoder.holdings?.total ?? "")
                }
                Repeater {
                    model: decoder.holdings?.positions ?? []
                    delegate: Entry {
                        required property var modelData
                        label: modelData.symbol
                        value: `${modelData.quantity}  ${modelData.value}`
                        ratio: modelData.share ?? 0
                    }
                }
                Prompt {
                    host: "nebuchadnezzar"
                    command: (decoder.land?.beat ?? 0) % 12 < 7 ? "█" : " "
                }
                Fact {
                    label: Lang.tr("Wheel: next")
                    value: Lang.tr("Right click: chart →")
                    ink: Style.accent
                }
            }
        }
    }
}
