import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property var coin
    property color ink: Style.skin.ink
    property color glow: Style.skin.glow
    property color dim: Style.skin.dim
    readonly property int weight: coin.active ? Font.Bold : Font.Normal

    implicitWidth: 396
    implicitHeight: 20

    CryptoCoinIcon {
        anchors.verticalCenter: parent.verticalCenter
        coin: root.coin
        size: 18
    }
    KitLabel {
        x: 26
        anchors.verticalCenter: parent.verticalCenter
        font.weight: root.weight
        color: root.coin.active ? root.glow : root.ink
        text: root.coin.symbol
    }
    CryptoSparkline {
        x: 70
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(0, changes.x - x - 82)
        height: 16
        series: root.coin.series
        stroke: Crypto.toneOf(root.coin.change_24h, root.dim)
        thickness: 1.2
        stepped: Style.pixelated
    }
    KitLabel {
        anchors.right: changes.left
        anchors.verticalCenter: parent.verticalCenter
        font.pixelSize: 12
        font.weight: root.weight
        color: root.ink
        text: root.coin.price
    }
    CryptoCells {
        id: changes
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        labels: Crypto.changesOf(root.coin)
        tones: labels.map(label => Crypto.toneOf(label, root.dim))
    }
}
