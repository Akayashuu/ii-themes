import QtQuick
import qs.modules.kit.core

Column {
    id: root
    readonly property var skin: Style.skin
    spacing: skin.gap

    Repeater {
        model: Crypto.alerts
        delegate: Plate {
            id: warning
            required property var modelData
            width: root.width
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
            delegate: CryptoQuote {
                required property var modelData
                width: parent?.width ?? 0
                coin: modelData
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
