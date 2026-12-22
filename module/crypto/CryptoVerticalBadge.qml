import QtQuick
import qs.modules.common
import qs.modules.common.widgets

Item {
    id: root
    property color accent: Crypto.stale ? Appearance.colors.colOnSurfaceVariant : Crypto.color(Crypto.trend)

    implicitWidth: Appearance.sizes.verticalBarWidth
    implicitHeight: column.implicitHeight

    Behavior on accent {
        animation: Appearance.animation.elementMoveFast.colorAnimation.createObject(this)
    }

    Connections {
        target: Crypto
        function onSymbolChanged() {
            swap.restart();
        }
    }

    NumberAnimation {
        id: swap
        target: column
        property: "opacity"
        from: 0
        to: 1
        duration: 180
        easing.type: Easing.OutCubic
    }

    Column {
        id: column
        anchors.centerIn: parent
        spacing: 1

        CryptoMark {
            anchors.horizontalCenter: parent.horizontalCenter
            size: Appearance.font.pixelSize.large
            color: root.accent
        }

        StyledText {
            width: root.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            textFormat: Text.PlainText
            font.pixelSize: Appearance.font.pixelSize.smallest
            color: Appearance.colors.colOnLayer1
            opacity: Crypto.stale ? 0.6 : 1
            text: Crypto.price
        }

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            textFormat: Text.PlainText
            font.pixelSize: Appearance.font.pixelSize.smallest
            color: root.accent
            text: Crypto.percent
        }
    }
}
