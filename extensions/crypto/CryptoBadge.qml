import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.common.widgets

Item {
    id: root
    property color accent: Crypto.stale ? Appearance.colors.colOnSurfaceVariant : Crypto.color(Crypto.trend)

    implicitWidth: row.implicitWidth + 16
    implicitHeight: Appearance.sizes.barHeight

    Behavior on accent {
        animation: Appearance.animation.elementMoveFast.colorAnimation.createObject(this)
    }

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: 3
        anchors.bottomMargin: 3
        radius: Appearance.rounding.small
        color: Qt.alpha(root.accent, Crypto.stale || Crypto.loading ? 0.06 : 0.14)
    }

    Connections {
        target: Crypto
        function onSymbolChanged() {
            swap.restart();
        }
    }

    ParallelAnimation {
        id: swap
        NumberAnimation { target: row; property: "opacity"; from: 0; to: 1; duration: 180; easing.type: Easing.OutCubic }
        NumberAnimation { target: row; property: "anchors.verticalCenterOffset"; from: 6; to: 0; duration: 180; easing.type: Easing.OutCubic }
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 5

        CryptoMark {
            size: Appearance.font.pixelSize.larger
            color: root.accent
        }

        StyledText {
            textFormat: Text.PlainText
            font.pixelSize: Appearance.font.pixelSize.smaller
            font.weight: Font.DemiBold
            color: root.accent
            text: Crypto.symbol
        }

        StyledText {
            textFormat: Text.PlainText
            font.pixelSize: Appearance.font.pixelSize.small
            color: Appearance.colors.colOnLayer1
            opacity: Crypto.stale ? 0.6 : 1
            text: Crypto.price
        }

        CryptoSparkline {
            visible: Crypto.series.length > 1
            implicitWidth: 34
            implicitHeight: Appearance.font.pixelSize.large
            series: Crypto.series
            stroke: root.accent
        }

        MaterialSymbol {
            iconSize: Appearance.font.pixelSize.normal
            color: root.accent
            text: Crypto.icon(Crypto.trend)
        }

        StyledText {
            textFormat: Text.PlainText
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: root.accent
            text: Crypto.percent
        }
    }
}
