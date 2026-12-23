import QtQuick
import qs.modules.kit.core
import qs.modules.kit.crypto
import qs.modules.kit.themes.tux

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                for (let y = 0; y < 17; y++) {
                    for (let x = 0; x < 19; x++) {
                        const corner = (x === 0 || x === 18) && (y === 0 || y === 16);
                        const edge = x === 0 || y === 0;
                        const shade = x === 18 || y === 16;
                        const gleam = wrap(x + y - time * 0.6, 70) < 3;
                        if (!corner)
                            paintPixels(context, 2 + x, 1 + y, 1, edge ? "#ffffff" : shade ? "#4f9fc0" : gleam ? "#ffffff" : x + y < 7 ? "#d4f6ff" : "#9fe0f2");
                    }
                }
                engrave(context, "#0f4a63");
            }
        }
    }

    Override {
        slot: "crypto.popup"

        Panorama {
            id: iceberg
            readonly property var holdings: Crypto.portfolio
            readonly property var headline: Crypto.splitPrice(Crypto.price)
            implicitWidth: 420
            implicitHeight: journal.y + journal.implicitHeight + 14
            radius: 4
            vitals: Crypto.vitals
            relief: Crypto.series.length > 1 ? Crypto.series : [Crypto.vitals.level]
            module: "crypto"

            PixelText {
                x: 15
                y: 14
                color: Style.skin.sky
                shade: Style.skin.skyShade
                text: Crypto.active?.name ?? Crypto.symbol
            }
            PixelText {
                anchors.right: parent.right
                anchors.rightMargin: 15
                y: 14
                color: Style.skin.skyDim
                shade: Style.skin.skyShade
                text: Crypto.stale ? "kernel panic" : Style.skin.words.crypto
            }
            Row {
                x: 15
                y: 42
                spacing: 9
                visible: !Crypto.loading
                PixelText {
                    pixelSize: 5
                    color: Crypto.stale ? Style.skin.skyDim : Style.skin.sky
                    shade: Style.skin.skyShade
                    text: iceberg.headline.value
                }
                PixelText {
                    y: 24
                    color: Style.skin.sky
                    shade: Style.skin.skyShade
                    text: iceberg.headline.unit
                }
            }
            PixelText {
                anchors.right: parent.right
                anchors.rightMargin: 15
                y: 50
                pixelSize: 3
                color: Style.trendColor(Crypto.trend)
                shade: Style.skin.skyShade
                text: Crypto.percent.replace("\u2212", "-")
            }

            Column {
                id: journal
                x: 15
                y: Style.skin.clearing + 26
                width: parent.width - 30
                spacing: 5

                Kernel {
                    message: Lang.tr("crypto: 1 h, 24 h, 7 d")
                }
                Repeater {
                    model: Crypto.alerts
                    delegate: Entry {
                        required property var modelData
                        state: " WARN "
                        light: Style.alert
                        message: modelData.title
                    }
                }
                Repeater {
                    model: Crypto.coins
                    delegate: Item {
                        id: unit
                        required property var modelData
                        readonly property color climate: Style.trendColor(modelData.trend)
                        width: parent.width
                        height: 18
                        Entry {
                            width: 150
                            state: unit.modelData.trend === "down" ? " DOWN " : "  UP  "
                            light: unit.climate
                            message: `${unit.modelData.symbol}${unit.modelData.active ? " *" : ""}`
                        }
                        CryptoSparkline {
                            x: 114
                            width: 54
                            height: 15
                            series: unit.modelData.series
                            stroke: unit.climate
                            stepped: true
                        }
                        Log {
                            anchors.right: changes.left
                            color: Style.text
                            text: unit.modelData.price
                        }
                        CryptoCells {
                            id: changes
                            anchors.right: parent.right
                            labels: Crypto.changesOf(unit.modelData)
                            tones: labels.map(label => Crypto.toneOf(label))
                        }
                    }
                }
                Entry {
                    visible: iceberg.holdings !== null
                    message: `Mounted ${Style.skin.words.portfolio}: ${iceberg.holdings?.total ?? ""} (${iceberg.holdings?.change_24h_pct ?? ""})`
                }
                Repeater {
                    model: iceberg.holdings?.positions ?? []
                    delegate: Entry {
                        required property var modelData
                        message: `${modelData.quantity} ${modelData.symbol}`
                        ratio: modelData.share ?? 0
                        value: modelData.value
                    }
                }
                Login {
                    host: "satoshi"
                    beat: iceberg.land?.beat ?? 0
                }
                Footer {
                    hint: Lang.tr("Wheel: next")
                    action: Lang.tr("Right click: chart →")
                }
            }
        }
    }
}
