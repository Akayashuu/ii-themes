import QtQuick
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.kit.core

Item {
    id: root
    property color accent: Crypto.stale ? Style.barDim : Crypto.color(Crypto.trend)

    readonly property bool engraved: Style.dressed && emblem.overridden && !Crypto.stale && !Crypto.loading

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
        spacing: Style.dressed ? 2 : 1

        Slot {
            id: emblem
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.engraved
            name: "crypto.mark"
            given: ({ symbol: Crypto.symbol, tone: root.accent, alarmed: Crypto.alerting })
        }

        CryptoMark {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: !root.engraved
            size: Style.dressed ? 24 : Appearance.font.pixelSize.large
            color: root.accent
        }

        StyledText {
            width: root.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            textFormat: Text.PlainText
            font.pixelSize: Style.dressed ? 13 : Appearance.font.pixelSize.smallest
            font.weight: Style.dressed ? Font.Bold : Font.Normal
            color: Style.barInk
            opacity: Crypto.stale ? 0.6 : 1
            text: Crypto.price
        }

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            textFormat: Text.PlainText
            font.pixelSize: Style.dressed ? 13 : Appearance.font.pixelSize.smallest
            font.weight: Style.dressed ? Font.Bold : Font.Normal
            color: root.accent
            text: Crypto.percent
        }
    }
}
