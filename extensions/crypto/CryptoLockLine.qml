import QtQuick
import qs.modules.kit.core

Item {
    id: root
    readonly property bool quoted: Crypto.active !== null

    implicitHeight: quoted ? line.implicitHeight : 0

    Row {
        id: line
        anchors.horizontalCenter: parent.horizontalCenter
        visible: root.quoted
        spacing: 10

        CryptoCoinIcon {
            anchors.verticalCenter: parent.verticalCenter
            coin: Crypto.active
            size: 22
        }
        KitLabel {
            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: 18
            font.weight: Font.DemiBold
            color: Crypto.stale ? Style.skin.skyDim : Style.skin.sky
            text: `${Crypto.symbol} ${Crypto.price}`
        }
        KitLabel {
            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: 18
            color: Crypto.stale ? Style.skin.skyDim : Style.trendColor(Crypto.trend)
            text: Crypto.percent
        }
    }
}
