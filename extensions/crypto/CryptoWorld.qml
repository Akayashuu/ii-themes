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

    CryptoPlates {
        id: plates
        x: 12
        y: root.skin.clearing + 14
        width: parent.width - 24
    }
}
