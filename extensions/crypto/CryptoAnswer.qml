import QtQuick
import qs.modules.kit.core

Item {
    id: root
    required property string query
    readonly property var coin: Crypto.lookUp(query)

    implicitHeight: coin ? 24 : 0

    Loader {
        anchors.fill: parent
        active: root.coin !== null
        sourceComponent: CryptoQuote {
            coin: root.coin
        }
    }
}
