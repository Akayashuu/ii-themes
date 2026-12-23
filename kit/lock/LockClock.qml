import QtQuick
import qs.services
import qs.modules.kit.core

Column {
    id: root
    property int grain: 16
    readonly property date now: DateTime.clock.date
    readonly property string today: `${Lang.date(now, "dddd")} ${Lang.date(now, "MMMM d")}`
    readonly property var skin: Style.skin
    spacing: grain

    PixelText {
        anchors.horizontalCenter: parent.horizontalCenter
        visible: Style.pixelated
        pixelSize: root.grain
        text: DateTime.time
        color: root.skin.sky
        shade: root.skin.skyShade
    }
    KitLabel {
        anchors.horizontalCenter: parent.horizontalCenter
        visible: !Style.pixelated
        font.pixelSize: root.grain * 9
        font.weight: Font.DemiBold
        color: root.skin.sky
        text: DateTime.time
    }

    PixelText {
        anchors.horizontalCenter: parent.horizontalCenter
        visible: Style.pixelated && PixelFont.covers(root.today)
        pixelSize: Math.max(2, Math.round(root.grain / 5))
        text: root.today
        color: root.skin.sky
        shade: root.skin.skyShade
    }
    KitLabel {
        anchors.horizontalCenter: parent.horizontalCenter
        visible: !Style.pixelated || !PixelFont.covers(root.today)
        font.pixelSize: root.grain + 6
        color: root.skin.sky
        text: root.today
    }
}
