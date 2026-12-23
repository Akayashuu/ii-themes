import QtQuick
import qs.modules.kit.core

Panorama {
    id: root
    readonly property var skin: Style.skin
    readonly property var headline: Crypto.splitPrice(Crypto.price)
    readonly property int summits: 20

    implicitWidth: 420
    implicitHeight: plates.y + plates.implicitHeight + 12
    vitals: Crypto.vitals
    module: "crypto"
    relief: {
        const series = Crypto.series;
        if (series.length < 2)
            return [Crypto.vitals.level];
        const stride = series.length / summits;
        return Array.from({ length: summits }, (unused, index) => {
            const slice = series.slice(Math.floor(index * stride), Math.max(Math.floor(index * stride) + 1, Math.floor((index + 1) * stride)));
            return 0.05 + 0.8 * slice.reduce((total, value) => total + value, 0) / slice.length;
        });
    }

    Repeater {
        model: Crypto.loading ? 0 : Math.floor(root.width / 9)
        delegate: Rectangle {
            required property int index
            readonly property bool last: x > root.width - 30
            x: index * 9
            y: Math.round(root.surfaceAt(x) / 3) * 3 - 3
            visible: x < root.width - 20
            width: last ? 9 : 3
            height: width
            color: Style.trendColor(Crypto.trend)
        }
    }

    CryptoCoinIcon {
        id: badge
        x: 15
        y: 13
        visible: Crypto.active !== null
        coin: Crypto.active ?? ({})
        size: 20
    }
    PixelText {
        x: Crypto.active ? 42 : 15
        y: 15
        text: Crypto.active?.name ?? Crypto.symbol
        color: root.skin.sky
        shade: root.skin.skyShade
    }
    PixelText {
        anchors.right: parent.right
        anchors.rightMargin: 15
        y: 15
        text: Crypto.stale ? Lang.tr("Offline") : root.skin.word("crypto", Lang.tr("24 h"))
        color: root.skin.skyDim
        shade: root.skin.skyShade
    }

    Row {
        x: 15
        y: 46
        spacing: 9
        visible: !Crypto.loading

        PixelText {
            pixelSize: 5
            text: root.headline.value
            color: Crypto.stale ? root.skin.skyDim : root.skin.sky
            shade: root.skin.skyShade
        }
        PixelText {
            y: 24
            text: root.headline.unit
            color: root.skin.sky
            shade: root.skin.skyShade
        }
    }
    PixelText {
        anchors.right: parent.right
        anchors.rightMargin: 15
        y: 55
        pixelSize: 3
        text: Crypto.percent.replace("\u2212", "-")
        color: Style.trendColor(Crypto.trend)
        shade: root.skin.skyShade
    }

    Column {
        id: plates
        x: 12
        y: root.skin.clearing + 14
        width: parent.width - 24
        spacing: root.skin.gap

        Repeater {
            model: Crypto.alerts
            delegate: Plate {
                id: warning
                required property var modelData
                width: plates.width
                place: 0
                hot: true

                KitLabel {
                    width: parent.width
                    elide: Text.ElideRight
                    font.pixelSize: 12
                    color: Style.alert
                    text: `${warning.modelData.kind === "below" ? "▼" : "▲"} ${warning.modelData.title}`
                }
            }
        }

        Plate {
            visible: Crypto.coins.length > 0
            width: parent.width
            place: 1
            title: root.skin.word("coins", Lang.tr("Watched"))
            aside: Crypto.periods.join("        ")

            Repeater {
                model: Crypto.coins
                delegate: Item {
                    id: row
                    required property var modelData
                    readonly property int weight: modelData.active ? Font.Bold : Font.Normal
                    width: parent?.width ?? 0
                    height: 20

                    CryptoCoinIcon {
                        coin: row.modelData
                        size: 18
                    }
                    KitLabel {
                        x: 26
                        font.weight: row.weight
                        color: row.modelData.active ? root.skin.glow : root.skin.ink
                        text: row.modelData.symbol
                    }
                    CryptoSparkline {
                        x: 70
                        width: 62
                        height: 16
                        series: row.modelData.series
                        stroke: Crypto.toneOf(row.modelData.change_24h, root.skin.dim)
                        thickness: 1.2
                        stepped: Style.pixelated
                    }
                    KitLabel {
                        anchors.right: changes.left
                        font.pixelSize: 12
                        font.weight: row.weight
                        color: root.skin.ink
                        text: row.modelData.price
                    }
                    CryptoCells {
                        id: changes
                        anchors.right: parent.right
                        labels: [row.modelData.change_1h, row.modelData.change_24h, row.modelData.change_7d]
                        tones: labels.map(label => Crypto.toneOf(label, root.skin.dim))
                    }
                }
            }
        }

        Plate {
            id: vault
            readonly property var holdings: Crypto.portfolio
            visible: holdings !== null
            width: parent.width
            place: 2
            title: root.skin.word("portfolio", Lang.tr("Portfolio"))
            aside: `${holdings?.change_24h ?? ""} ${holdings?.change_24h_pct ?? ""}`

            PixelText {
                text: (vault.holdings?.total ?? "")
                color: root.skin.ink
            }
            Repeater {
                model: vault.holdings?.positions ?? []
                delegate: Item {
                    id: holding
                    required property var modelData
                    width: parent.width
                    height: 17

                    KitLabel {
                        color: root.skin.ink
                        text: holding.modelData.symbol
                    }
                    Meter {
                        x: 46
                        y: 4
                        width: parent.width - 216
                        ratio: holding.modelData.share ?? 0
                        ink: holding.modelData.color
                    }
                    KitLabel {
                        anchors.right: parent.right
                        anchors.rightMargin: 78
                        font.pixelSize: 12
                        color: root.skin.dim
                        text: holding.modelData.quantity
                    }
                    KitLabel {
                        anchors.right: parent.right
                        font.pixelSize: 12
                        color: root.skin.ink
                        text: holding.modelData.value
                    }
                }
            }
        }

        Plate {
            width: parent.width
            place: 3

            Item {
                width: parent.width
                height: 15

                KitLabel {
                    font.pixelSize: 11
                    color: root.skin.dim
                    text: Lang.tr("Wheel: next")
                }
                KitLabel {
                    anchors.right: parent.right
                    font.pixelSize: 11
                    color: root.skin.glow
                    text: Lang.tr("Right click: chart →")
                }
            }
        }
    }
}
