import QtQuick
import qs.modules.kit.core
import qs.modules.kit.crypto
import qs.modules.kit.themes.snake

Dress {
    Override {
        slot: "crypto.mark"

        BarMark {
            onDrawn: context => {
                paintBlock(context, 11, 0, 1, 3, "#1d2a10");
                paintBlock(context, 12, 1, 4, 1, "#1d2a10");
                paintBlock(context, 13, 0, 3, 1, "#1d2a10");
                disc(context, 8, (distance, angle, x, y) => y > 7 && x === 0 || y < -6 && Math.abs(x) < 2 ? null : distance > 5.5 && angle > -2.7 && angle < -2 ? "#d3e88a" : "#1d2a10", centre, 10);
                engrave(context, "#c9e07f", centre, 10);
            }
        }
    }

    Override {
        slot: "crypto.popup"

        Panorama {
            id: market
            readonly property var headline: Crypto.splitPrice(Crypto.price)
            readonly property int inner: width - 48

            implicitWidth: 420
            implicitHeight: shelf.y + shelf.implicitHeight + 22
            vitals: Crypto.vitals
            module: "crypto"
            relief: Crypto.series.length > 1 ? Crypto.series.map(value => 0.05 + 0.8 * value) : [Crypto.vitals.level]

            function sign(label) {
                const change = Crypto.numeric(label);
                return change > 0 ? "▲" : change < 0 ? "▼" : "=";
            }

            PixelText {
                x: 24
                y: 14
                color: Style.theme.pen
                text: Crypto.active?.name ?? Crypto.symbol
            }
            PixelText {
                anchors.right: parent.right
                anchors.rightMargin: 24
                y: 14
                color: Style.theme.pencil
                text: Crypto.stale ? Lang.tr("Offline") : Style.skin.word("crypto", "")
            }
            Rectangle {
                x: 24
                y: 34
                width: market.inner
                height: 2
                color: Style.theme.pen
            }
            Row {
                x: 24
                y: 46
                spacing: 8
                visible: !Crypto.loading

                PixelText {
                    pixelSize: 5
                    color: Style.theme.pen
                    text: market.headline.value
                }
                PixelText {
                    y: 24
                    color: Style.theme.pen
                    text: market.headline.unit
                }
            }
            Rectangle {
                anchors.right: parent.right
                anchors.rightMargin: 24
                y: 48
                visible: !Crypto.loading
                width: move.width + 14
                height: 32
                color: Style.theme.pen

                PixelText {
                    id: move
                    x: 7
                    y: 6
                    pixelSize: 3
                    color: Style.theme.glass
                    text: Crypto.percent.replace("\u2212", "-")
                }
            }

            Column {
                id: shelf
                x: 24
                y: 222
                width: market.inner
                spacing: 7

                Repeater {
                    model: Crypto.alerts
                    delegate: Rectangle {
                        id: warning
                        required property var modelData
                        width: shelf.width
                        height: 24
                        color: Style.theme.pen

                        KitLabel {
                            x: 8
                            width: parent.width - 16
                            anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideRight
                            font.pixelSize: 12
                            font.weight: Font.Bold
                            color: Style.theme.glass
                            text: `! ${warning.modelData.title}`
                        }
                    }
                }
                Item {
                    visible: Crypto.coins.length > 0
                    width: parent.width
                    height: 18

                    KitLabel {
                        font.pixelSize: 11
                        font.weight: Font.Bold
                        color: Style.theme.pen
                        text: Style.skin.word("coins", "")
                    }
                    CryptoCells {
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        labels: Crypto.periods
                        tones: labels.map(() => Style.theme.pencil)
                    }
                    Rectangle {
                        y: 17
                        width: parent.width
                        height: 2
                        color: Style.theme.pen
                    }
                }
                Repeater {
                    model: Crypto.coins
                    delegate: Rectangle {
                        id: row
                        required property var modelData
                        readonly property color ink: modelData.active ? Style.theme.glass : Style.theme.pen
                        width: shelf.width
                        height: 24
                        color: modelData.active ? Style.theme.pen : "transparent"

                        KitLabel {
                            x: 6
                            anchors.verticalCenter: parent.verticalCenter
                            font.weight: Font.Bold
                            color: row.ink
                            text: `${market.sign(row.modelData.change_24h)} ${row.modelData.symbol}`
                        }
                        CryptoSparkline {
                            x: 68
                            y: 3
                            width: 56
                            height: 18
                            series: row.modelData.series
                            stroke: row.ink
                            stepped: true
                        }
                        KitLabel {
                            anchors.right: changes.left
                            anchors.verticalCenter: parent.verticalCenter
                            font.weight: Font.Bold
                            color: row.ink
                            text: row.modelData.price
                        }
                        CryptoCells {
                            id: changes
                            anchors.right: parent.right
                            anchors.rightMargin: 6
                            anchors.verticalCenter: parent.verticalCenter
                            labels: Crypto.changesOf(row.modelData)
                            tones: labels.map(() => row.ink)
                        }
                    }
                }
                Item {
                    id: larder
                    readonly property var holdings: Crypto.portfolio
                    visible: holdings !== null
                    width: parent.width
                    height: stock.implicitHeight

                    Column {
                        id: stock
                        width: parent.width
                        spacing: 6

                        Rectangle {
                            width: parent.width
                            height: 2
                            color: Style.theme.pen
                        }
                        Item {
                            width: parent.width
                            height: 18

                            PixelText {
                                color: Style.theme.pen
                                text: larder.holdings?.total ?? ""
                            }
                            KitLabel {
                                anchors.right: parent.right
                                font.pixelSize: 12
                                color: Style.theme.pen
                                text: `${larder.holdings?.change_24h ?? ""} ${larder.holdings?.change_24h_pct ?? ""}`
                            }
                        }
                        Repeater {
                            model: larder.holdings?.positions ?? []
                            delegate: Item {
                                id: holding
                                required property var modelData
                                width: stock.width
                                height: 17

                                KitLabel {
                                    font.weight: Font.Bold
                                    color: Style.theme.pen
                                    text: holding.modelData.symbol
                                }
                                Blocks {
                                    x: 46
                                    y: 5
                                    width: parent.width - 206
                                    ratio: holding.modelData.share ?? 0
                                }
                                KitLabel {
                                    anchors.right: parent.right
                                    anchors.rightMargin: 78
                                    font.pixelSize: 12
                                    color: Style.theme.pencil
                                    text: holding.modelData.quantity
                                }
                                KitLabel {
                                    anchors.right: parent.right
                                    font.pixelSize: 12
                                    color: Style.theme.pen
                                    text: holding.modelData.value
                                }
                            }
                        }
                    }
                }
                Rectangle {
                    width: parent.width
                    height: 2
                    color: Style.theme.pen
                }
                Item {
                    width: parent.width
                    height: 16

                    KitLabel {
                        font.pixelSize: 11
                        color: Style.theme.pencil
                        text: Lang.tr("Wheel: next")
                    }
                    KitLabel {
                        anchors.right: parent.right
                        font.pixelSize: 11
                        font.weight: Font.Bold
                        color: Style.theme.pen
                        text: Lang.tr("Right click: chart →")
                    }
                }
            }
        }
    }
}
