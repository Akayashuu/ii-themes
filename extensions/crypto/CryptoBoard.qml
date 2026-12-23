import QtQuick
import qs.modules.common.widgets
import qs.modules.kit.controls
import qs.modules.kit.core

Item {
    id: root

    KitLabel {
        visible: !notice.visible
        font.pixelSize: 11
        color: Style.skin.dim
        text: Crypto.stale ? Lang.tr("Offline") : Lang.tr("Watched")
    }
    CryptoCells {
        anchors.right: parent.right
        visible: !notice.visible
        labels: Crypto.periods
        tones: labels.map(() => Style.skin.dim)
    }
    KitLabel {
        id: notice
        anchors.centerIn: parent
        visible: Crypto.coins.length === 0
        color: Style.skin.dim
        text: Crypto.loading ? Lang.tr("Waiting for prices") : Lang.tr("Offline")
    }

    StyledListView {
        y: 20
        width: parent.width
        height: parent.height - y - 34
        clip: true
        spacing: 2
        popin: false
        animateAppearance: false
        model: Crypto.coins
        delegate: MouseArea {
            id: row
            required property var modelData
            required property int index
            width: ListView.view?.width ?? 0
            height: 24
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Crypto.select(index)

            Rectangle {
                anchors.fill: parent
                color: Qt.alpha(Style.skin.ink, row.containsMouse ? 0.1 : 0)
            }
            CryptoQuote {
                anchors.fill: parent
                coin: row.modelData
            }
        }
    }

    CryptoActions {
        anchors.bottom: parent.bottom
        width: parent.width
    }
}
